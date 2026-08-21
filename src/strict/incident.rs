//! Fail-closed strict launch and incident state machine.

use anyhow::{bail, Result};

#[derive(Debug, Clone, Copy, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
#[serde(rename_all = "SCREAMING_SNAKE_CASE")]
pub enum NetworkState {
    Design,
    Staged,
    PartialLaunch,
    Active,
    HaltDeclared,
    EvidenceFrozen,
    RecoveryCandidate,
    Requalifying,
    ResumeAuthorized,
    LaunchAborted,
    ResetOrNewNetworkPending,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
#[serde(rename_all = "SCREAMING_SNAKE_CASE")]
pub enum RecoveryTarget {
    Undecided,
    Staged,
    Active,
    LaunchAborted,
    ResetOrNewNetworkPending,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Transition {
    Stage,
    BeginPartialLaunch,
    Activate,
    HaltDeclared,
    EvidenceFreeze,
    RecoveryCandidate,
    LaunchAborted,
    ResetOrNewNetworkPending,
    BeginRequalifying,
    ReturnToStaged,
    ResumeAuthorized,
    ResumeActive,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct IncidentStateMachine {
    state: NetworkState,
    origin_state: Option<NetworkState>,
    recovery_target: Option<RecoveryTarget>,
}

impl Default for IncidentStateMachine {
    fn default() -> Self {
        Self {
            state: NetworkState::Design,
            origin_state: None,
            recovery_target: None,
        }
    }
}

impl IncidentStateMachine {
    pub fn state(&self) -> NetworkState {
        self.state
    }

    pub fn origin_state(&self) -> Option<NetworkState> {
        self.origin_state
    }

    pub fn recovery_target(&self) -> Option<RecoveryTarget> {
        self.recovery_target
    }

    /// Only ACTIVE permits production service. Every unknown or intermediate
    /// state remains fail-closed.
    pub fn production_service_enabled(&self) -> bool {
        self.state == NetworkState::Active
    }

    pub fn apply(&mut self, transition: Transition) -> Result<()> {
        use NetworkState as S;
        use RecoveryTarget as R;
        use Transition as T;

        let current = self.state;
        match (current, transition) {
            (S::Design, T::Stage) => self.state = S::Staged,
            (S::Staged, T::BeginPartialLaunch) => self.state = S::PartialLaunch,
            (S::PartialLaunch, T::Activate) => self.state = S::Active,

            (S::Staged | S::PartialLaunch | S::Active, T::HaltDeclared) => {
                self.origin_state = Some(current);
                self.recovery_target = Some(R::Undecided);
                self.state = S::HaltDeclared;
            }
            (S::HaltDeclared, T::EvidenceFreeze) => self.state = S::EvidenceFrozen,

            (S::EvidenceFrozen, T::RecoveryCandidate) => {
                self.recovery_target = Some(if self.origin_state == Some(S::Active) {
                    R::Active
                } else {
                    R::Staged
                });
                self.state = S::RecoveryCandidate;
            }
            (S::EvidenceFrozen, T::LaunchAborted)
                if matches!(self.origin_state, Some(S::Staged | S::PartialLaunch)) =>
            {
                self.recovery_target = Some(R::LaunchAborted);
                self.state = S::LaunchAborted;
            }
            (S::EvidenceFrozen, T::ResetOrNewNetworkPending) => {
                self.recovery_target = Some(R::ResetOrNewNetworkPending);
                self.state = S::ResetOrNewNetworkPending;
            }
            (S::RecoveryCandidate, T::BeginRequalifying) => self.state = S::Requalifying,
            (S::Requalifying, T::ReturnToStaged) if self.recovery_target == Some(R::Staged) => {
                self.state = S::Staged;
                self.origin_state = None;
                self.recovery_target = None;
            }
            (S::Requalifying, T::ResumeAuthorized) if self.recovery_target == Some(R::Active) => {
                self.state = S::ResumeAuthorized;
            }
            (S::ResumeAuthorized, T::ResumeActive) if self.recovery_target == Some(R::Active) => {
                self.state = S::Active;
                self.origin_state = None;
                self.recovery_target = None;
            }
            _ => bail!(
                "invalid strict incident transition {:?} from {:?}",
                transition,
                current
            ),
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn reach_active(machine: &mut IncidentStateMachine) {
        machine.apply(Transition::Stage).unwrap();
        machine.apply(Transition::BeginPartialLaunch).unwrap();
        machine.apply(Transition::Activate).unwrap();
    }

    #[test]
    fn production_is_enabled_only_in_active() {
        let mut machine = IncidentStateMachine::default();
        assert!(!machine.production_service_enabled());
        machine.apply(Transition::Stage).unwrap();
        assert!(!machine.production_service_enabled());
        machine.apply(Transition::BeginPartialLaunch).unwrap();
        assert!(!machine.production_service_enabled());
        machine.apply(Transition::Activate).unwrap();
        assert!(machine.production_service_enabled());
        machine.apply(Transition::HaltDeclared).unwrap();
        assert!(!machine.production_service_enabled());
    }

    #[test]
    fn preactive_recovery_returns_only_to_staged() {
        let mut machine = IncidentStateMachine::default();
        machine.apply(Transition::Stage).unwrap();
        machine.apply(Transition::BeginPartialLaunch).unwrap();
        machine.apply(Transition::HaltDeclared).unwrap();
        assert_eq!(machine.origin_state(), Some(NetworkState::PartialLaunch));
        machine.apply(Transition::EvidenceFreeze).unwrap();
        machine.apply(Transition::RecoveryCandidate).unwrap();
        assert_eq!(machine.recovery_target(), Some(RecoveryTarget::Staged));
        machine.apply(Transition::BeginRequalifying).unwrap();
        assert!(machine.apply(Transition::ResumeAuthorized).is_err());
        machine.apply(Transition::ReturnToStaged).unwrap();
        assert_eq!(machine.state(), NetworkState::Staged);
    }

    #[test]
    fn active_recovery_requires_resume_authorized() {
        let mut machine = IncidentStateMachine::default();
        reach_active(&mut machine);
        machine.apply(Transition::HaltDeclared).unwrap();
        machine.apply(Transition::EvidenceFreeze).unwrap();
        machine.apply(Transition::RecoveryCandidate).unwrap();
        machine.apply(Transition::BeginRequalifying).unwrap();
        assert!(machine.apply(Transition::ReturnToStaged).is_err());
        machine.apply(Transition::ResumeAuthorized).unwrap();
        assert!(!machine.production_service_enabled());
        machine.apply(Transition::ResumeActive).unwrap();
        assert!(machine.production_service_enabled());
    }

    #[test]
    fn abort_is_terminal_and_forbidden_after_active_origin() {
        let mut preactive = IncidentStateMachine::default();
        preactive.apply(Transition::Stage).unwrap();
        preactive.apply(Transition::HaltDeclared).unwrap();
        preactive.apply(Transition::EvidenceFreeze).unwrap();
        preactive.apply(Transition::LaunchAborted).unwrap();
        assert_eq!(preactive.state(), NetworkState::LaunchAborted);
        assert!(preactive.apply(Transition::Stage).is_err());

        let mut active = IncidentStateMachine::default();
        reach_active(&mut active);
        active.apply(Transition::HaltDeclared).unwrap();
        active.apply(Transition::EvidenceFreeze).unwrap();
        assert!(active.apply(Transition::LaunchAborted).is_err());
    }
}
