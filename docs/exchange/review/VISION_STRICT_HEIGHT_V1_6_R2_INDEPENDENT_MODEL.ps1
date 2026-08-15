# Vision-Core v1.6-r2 independent design-conformance model
#
# Non-production review tooling. Imports no Vision-Core code, opens no
# database, uses no owner-model function, and performs no network operation.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param([string]$Id,[string]$Area,[string]$Expected,[string]$Actual)
    $Results.Add([pscustomobject]@{
        Vector=$Id; Area=$Area; Expected=$Expected; Actual=$Actual
        Status=$(if($Expected -eq $Actual){'PASS'}else{'FAIL'})
    })
}

function Test-StateEdge {
    param(
        [string]$From,
        [string]$To,
        [string]$Origin='NONE',
        [string]$Target='NONE',
        [bool]$GovernanceApproved=$false
    )

    $PreActive = $Origin -in @('STAGED','PARTIAL_LAUNCH')
    $ExpectedRecoveryTarget = if($PreActive){'STAGED'}elseif($Origin -eq 'ACTIVE'){'ACTIVE'}else{'INVALID'}

    if($From -eq 'DESIGN' -and $To -eq 'STAGED' -and $Origin -eq 'NONE' -and $Target -eq 'NONE'){return 'Allowed'}
    if($From -eq 'STAGED' -and $To -eq 'PARTIAL_LAUNCH' -and $Origin -eq 'NONE' -and $Target -eq 'NONE'){return 'Allowed'}
    if($From -eq 'PARTIAL_LAUNCH' -and $To -eq 'ACTIVE' -and $Origin -eq 'NONE' -and $Target -eq 'NONE'){return 'Allowed'}

    if($From -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $To -eq 'HALT_DECLARED'){
        if($Origin -eq $From -and $Target -eq 'UNDECIDED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'HALT_DECLARED' -and $To -eq 'EVIDENCE_FROZEN'){
        if($Origin -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $Target -eq 'UNDECIDED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'RECOVERY_CANDIDATE'){
        if($Target -eq $ExpectedRecoveryTarget){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'LAUNCH_ABORTED'){
        if($PreActive -and $Target -eq 'LAUNCH_ABORTED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'RESET_OR_NEW_NETWORK_PENDING'){
        if($Origin -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and
           $Target -eq 'RESET_OR_NEW_NETWORK_PENDING' -and $GovernanceApproved){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'RECOVERY_CANDIDATE' -and $To -eq 'REQUALIFYING'){
        if($Target -eq $ExpectedRecoveryTarget){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'REQUALIFYING' -and $To -eq 'STAGED'){
        if($PreActive -and $Target -eq 'STAGED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'REQUALIFYING' -and $To -eq 'RESUME_AUTHORIZED'){
        if($Origin -eq 'ACTIVE' -and $Target -eq 'ACTIVE'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'RESUME_AUTHORIZED' -and $To -eq 'ACTIVE'){
        if($Origin -eq 'ACTIVE' -and $Target -eq 'ACTIVE'){return 'Allowed'}
        return 'Denied'
    }
    return 'Denied'
}

function Test-Directive {
    param(
        [string]$Action,
        [int]$AuthenticatedChannels,
        [bool]$MatchingHashes,
        [bool]$IcSignatureValid=$true,
        [bool]$OwnerSignatureValid=$false,
        [bool]$LaunchMatch=$true,
        [bool]$NotExpired=$true,
        [int]$Sequence=5,
        [int]$ExpectedSequence=5,
        [bool]$PriorHashMatch=$true,
        [bool]$IcKeySuspected=$false,
        [bool]$OwnerKeySuspected=$false,
        [bool]$GovernanceApproved=$false
    )

    if($Action -eq 'LOCAL_HALT'){return 'LocalSafetyOnly'}
    if($IcKeySuspected){return 'RejectSuspectIc'}
    if(-not $IcSignatureValid){return 'RejectWrongIc'}
    if(-not $LaunchMatch){return 'RejectWrongLaunch'}
    if(-not $NotExpired){return 'RejectExpired'}
    if($Sequence -ne $ExpectedSequence){return 'RejectSequence'}
    if(-not $PriorHashMatch){return 'RejectPriorHash'}

    $Safety = $Action -in @('HALT_DECLARED','EVIDENCE_FREEZE')
    $Direction = $Action -in @('RECOVERY_CANDIDATE','LAUNCH_ABORTED','RESET_OR_NEW_NETWORK_PENDING')
    $TwoChannel = $Action -in @(
        'ACTIVATE','RECOVERY_CANDIDATE','LAUNCH_ABORTED',
        'RESET_OR_NEW_NETWORK_PENDING','RETURN_TO_STAGED',
        'RESUME_AUTHORIZED','COHORT_AMENDMENT'
    )

    if($Safety){
        if($AuthenticatedChannels -lt 1){return 'RejectNoChannel'}
        if($AuthenticatedChannels -ge 2 -and -not $MatchingHashes){return 'AcceptSafetyInvestigateConflict'}
        return 'AcceptSafety'
    }
    if($TwoChannel){
        if($AuthenticatedChannels -ne 2 -or -not $MatchingHashes){return 'HoldHalted'}
        if($OwnerKeySuspected){return 'HoldOwnerCompromised'}
    }
    if($Direction){
        if(-not $OwnerSignatureValid){return 'RejectMissingOwner'}
        if($Action -eq 'RESET_OR_NEW_NETWORK_PENDING' -and -not $GovernanceApproved){return 'RejectMissingGovernance'}
        return 'AcceptDirection'
    }
    if($TwoChannel){return 'AcceptEnable'}
    return 'RejectUnknownAction'
}

function Test-NewLaunchAfterAbort {
    param(
        [string]$AbortedLaunchId,
        [string]$NewLaunchId,
        [int]$NewSequence,
        [bool]$NewPriorHashIsNull,
        [bool]$NewOwnerManifest
    )
    if($AbortedLaunchId -eq $NewLaunchId){return 'RejectReusedLaunch'}
    if($NewSequence -ne 0 -or -not $NewPriorHashIsNull){return 'RejectReusedChain'}
    if(-not $NewOwnerManifest){return 'RejectMissingManifest'}
    return 'AcceptNewLaunch'
}

function Test-DirectiveContinuation {
    param(
        [string]$PriorLaunch,
        [string]$NextLaunch,
        [int]$PriorSequence,
        [int]$NextSequence,
        [bool]$PriorDigestMatch
    )
    if($PriorLaunch -ne $NextLaunch){return 'RejectLaunchChange'}
    if($NextSequence -ne ($PriorSequence + 1)){return 'RejectSequence'}
    if(-not $PriorDigestMatch){return 'RejectPriorHash'}
    return 'ContinueChain'
}

function Test-StartupPhase1 {
    param(
        [bool]$PathSafe=$true,
        [bool]$ControlsValid=$true,
        [bool]$FilesystemResidue=$false,
        [bool]$InternalKeyMismatch=$false
    )
    if(-not $PathSafe){return 'RejectPath'}
    if(-not $ControlsValid){return 'RejectControls'}
    if($FilesystemResidue){return 'DowngradeResidueDetected'}
    if($InternalKeyMismatch){return 'InternalKeysOutOfScope'}
    return 'PassPhase1'
}

function Test-StartupPhase2 {
    param(
        [bool]$Phase1Passed=$true,
        [bool]$SealedCopyVerified=$true,
        [bool]$RecoveryWritesRecorded=$true,
        [bool]$SchemaAndKeysValid=$true,
        [bool]$SemanticReplayValid=$true
    )
    if(-not $Phase1Passed){return 'RejectBeforeOpen'}
    if(-not $SealedCopyVerified){return 'RejectNoEvidenceCopy'}
    if(-not $RecoveryWritesRecorded){return 'CloseUnreadyUnrecordedRecovery'}
    if(-not $SchemaAndKeysValid){return 'CloseUnreadyPreserveEvidence'}
    if(-not $SemanticReplayValid){return 'CloseUnreadySemanticFailure'}
    return 'Ready'
}

# Every allowed network edge.
$AllowedEdges = @(
    @('EDGE-001','DESIGN','STAGED','NONE','NONE',$false),
    @('EDGE-002','STAGED','PARTIAL_LAUNCH','NONE','NONE',$false),
    @('EDGE-003','PARTIAL_LAUNCH','ACTIVE','NONE','NONE',$false),
    @('INC-013','STAGED','HALT_DECLARED','STAGED','UNDECIDED',$false),
    @('INC-014','PARTIAL_LAUNCH','HALT_DECLARED','PARTIAL_LAUNCH','UNDECIDED',$false),
    @('EDGE-006','ACTIVE','HALT_DECLARED','ACTIVE','UNDECIDED',$false),
    @('EDGE-007','HALT_DECLARED','EVIDENCE_FROZEN','STAGED','UNDECIDED',$false),
    @('EDGE-008','HALT_DECLARED','EVIDENCE_FROZEN','PARTIAL_LAUNCH','UNDECIDED',$false),
    @('EDGE-009','HALT_DECLARED','EVIDENCE_FROZEN','ACTIVE','UNDECIDED',$false),
    @('INC-015','EVIDENCE_FROZEN','LAUNCH_ABORTED','PARTIAL_LAUNCH','LAUNCH_ABORTED',$false),
    @('INC-016A','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','STAGED',$false),
    @('INC-016B','RECOVERY_CANDIDATE','REQUALIFYING','PARTIAL_LAUNCH','STAGED',$false),
    @('INC-016C','REQUALIFYING','STAGED','PARTIAL_LAUNCH','STAGED',$false),
    @('EDGE-014','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','ACTIVE','ACTIVE',$false),
    @('EDGE-015','RECOVERY_CANDIDATE','REQUALIFYING','ACTIVE','ACTIVE',$false),
    @('EDGE-016','REQUALIFYING','RESUME_AUTHORIZED','ACTIVE','ACTIVE',$false),
    @('EDGE-017','RESUME_AUTHORIZED','ACTIVE','ACTIVE','ACTIVE',$false),
    @('EDGE-018','EVIDENCE_FROZEN','RESET_OR_NEW_NETWORK_PENDING','ACTIVE','RESET_OR_NEW_NETWORK_PENDING',$true)
)
foreach($v in $AllowedEdges){
    Add-Result $v[0] 'state' 'Allowed' (Test-StateEdge $v[1] $v[2] $v[3] $v[4] $v[5])
}

# Representative forbidden/cross-origin edges and immutable metadata guards.
$DeniedEdges = @(
    @('INC-017A','REQUALIFYING','RESUME_AUTHORIZED','PARTIAL_LAUNCH','STAGED',$false),
    @('INC-017B','REQUALIFYING','STAGED','ACTIVE','ACTIVE',$false),
    @('CROSS-001','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','ACTIVE',$false),
    @('CROSS-002','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','ACTIVE','STAGED',$false),
    @('GUARD-001','STAGED','HALT_DECLARED','ACTIVE','UNDECIDED',$false),
    @('GUARD-002','HALT_DECLARED','EVIDENCE_FROZEN','STAGED','ACTIVE',$false),
    @('ABORT-001','EVIDENCE_FROZEN','LAUNCH_ABORTED','ACTIVE','LAUNCH_ABORTED',$false),
    @('ABORT-002','LAUNCH_ABORTED','DESIGN','PARTIAL_LAUNCH','LAUNCH_ABORTED',$false),
    @('RESET-001','EVIDENCE_FROZEN','RESET_OR_NEW_NETWORK_PENDING','ACTIVE','RESET_OR_NEW_NETWORK_PENDING',$false),
    @('PROTO-001','ACTIVE','PROTOCOL_4','ACTIVE','ACTIVE',$false)
)
foreach($v in $DeniedEdges){
    Add-Result $v[0] 'state' 'Denied' (Test-StateEdge $v[1] $v[2] $v[3] $v[4] $v[5])
}

# Required incident vectors INC-018 through INC-021 and channel/key attacks.
Add-Result 'INC-018' 'chain' 'ContinueChain' (Test-DirectiveContinuation 'launch-a' 'launch-a' 9 10 $true)
Add-Result 'CHAIN-002' 'chain' 'RejectSequence' (Test-DirectiveContinuation 'launch-a' 'launch-a' 9 11 $true)
Add-Result 'CHAIN-003' 'chain' 'RejectLaunchChange' (Test-DirectiveContinuation 'launch-a' 'launch-b' 9 10 $true)
Add-Result 'INC-019' 'channel' 'HoldHalted' (Test-Directive 'RETURN_TO_STAGED' 1 $true)
Add-Result 'INC-020' 'channel' 'HoldHalted' (Test-Directive 'RESUME_AUTHORIZED' 2 $false)
Add-Result 'INC-021' 'authority' 'RejectMissingOwner' (Test-Directive 'RECOVERY_CANDIDATE' 2 $true $true $false)
Add-Result 'CHAN-001' 'channel' 'AcceptSafety' (Test-Directive 'HALT_DECLARED' 1 $true)
Add-Result 'CHAN-002' 'channel' 'AcceptSafety' (Test-Directive 'EVIDENCE_FREEZE' 1 $true)
Add-Result 'CHAN-003' 'channel' 'AcceptSafetyInvestigateConflict' (Test-Directive 'HALT_DECLARED' 2 $false)
Add-Result 'CHAN-004' 'channel' 'AcceptEnable' (Test-Directive 'ACTIVATE' 2 $true)
Add-Result 'CHAN-005' 'channel' 'AcceptEnable' (Test-Directive 'COHORT_AMENDMENT' 2 $true)
Add-Result 'AUTH-001' 'authority' 'AcceptDirection' (Test-Directive 'LAUNCH_ABORTED' 2 $true $true $true)
Add-Result 'AUTH-002' 'authority' 'RejectMissingGovernance' (Test-Directive 'RESET_OR_NEW_NETWORK_PENDING' 2 $true $true $true $true $true 5 5 $true $false $false $false)
Add-Result 'AUTH-003' 'authority' 'AcceptDirection' (Test-Directive 'RESET_OR_NEW_NETWORK_PENDING' 2 $true $true $true $true $true 5 5 $true $false $false $true)
Add-Result 'AUTH-004' 'authority' 'RejectSuspectIc' (Test-Directive 'RESUME_AUTHORIZED' 2 $true $true $false $true $true 5 5 $true $true)
Add-Result 'AUTH-005' 'authority' 'HoldOwnerCompromised' (Test-Directive 'RECOVERY_CANDIDATE' 2 $true $true $true $true $true 5 5 $true $false $true)
Add-Result 'AUTH-006' 'authority' 'LocalSafetyOnly' (Test-Directive 'LOCAL_HALT' 0 $false $false)
Add-Result 'DIR-001' 'directive' 'RejectWrongIc' (Test-Directive 'HALT_DECLARED' 1 $true $false)
Add-Result 'DIR-002' 'directive' 'RejectWrongLaunch' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $false)
Add-Result 'DIR-003' 'directive' 'RejectExpired' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $false)
Add-Result 'DIR-004' 'directive' 'RejectSequence' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $true 4 5)
Add-Result 'DIR-005' 'directive' 'RejectPriorHash' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $true 5 5 $false)

Add-Result 'ABORT-NEW-001' 'launch' 'AcceptNewLaunch' (Test-NewLaunchAfterAbort 'launch-a' 'launch-b' 0 $true $true)
Add-Result 'ABORT-NEW-002' 'launch' 'RejectReusedLaunch' (Test-NewLaunchAfterAbort 'launch-a' 'launch-a' 0 $true $true)
Add-Result 'ABORT-NEW-003' 'launch' 'RejectReusedChain' (Test-NewLaunchAfterAbort 'launch-a' 'launch-b' 10 $false $true)

# Two-phase startup and DOWN-010 through DOWN-012.
Add-Result 'DOWN-010A' 'startup' 'PassPhase1' (Test-StartupPhase1)
Add-Result 'DOWN-010B' 'startup' 'InternalKeysOutOfScope' (Test-StartupPhase1 $true $true $false $true)
Add-Result 'DOWN-010C' 'startup' 'DowngradeResidueDetected' (Test-StartupPhase1 $true $true $true $false)
Add-Result 'DOWN-011A' 'startup' 'RejectNoEvidenceCopy' (Test-StartupPhase2 $true $false)
Add-Result 'DOWN-011B' 'startup' 'CloseUnreadyUnrecordedRecovery' (Test-StartupPhase2 $true $true $false)
Add-Result 'DOWN-011C' 'startup' 'Ready' (Test-StartupPhase2)
Add-Result 'DOWN-012' 'startup' 'CloseUnreadyPreserveEvidence' (Test-StartupPhase2 $true $true $true $false)
Add-Result 'START-SEM-001' 'startup' 'CloseUnreadySemanticFailure' (Test-StartupPhase2 $true $true $true $true $false)

# Preserved terminal-height arithmetic contract.
$Interval=[uint64]2102400
$Maximum=[uint64]269107199
Add-Result 'HGT-R2-001' 'height' '127' ([string]([uint64][Math]::Floor($Maximum / $Interval)))
Add-Result 'HGT-R2-002' 'height' '128' ([string]([uint64][Math]::Floor(($Maximum + 1) / $Interval)))
Add-Result 'HGT-R2-003' 'height' 'True' ([string]($Maximum -eq ($Interval * 128 - 1)))

$Results | Format-Table -AutoSize
$PassCount=@($Results|Where-Object Status -eq 'PASS').Count
$FailCount=@($Results|Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$PassCount fail=$FailCount total=$($Results.Count)"
if($FailCount -gt 0){exit 1}
