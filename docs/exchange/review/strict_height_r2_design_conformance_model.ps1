# Vision-Core v1.6-r2 owner design-conformance model
# Non-production review tooling. Imports no Core code and opens no database.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Results = [System.Collections.Generic.List[object]]::new()

function Add-Result([string]$Id,[string]$Expected,[string]$Actual) {
    $Results.Add([pscustomobject]@{
        Vector=$Id; Expected=$Expected; Actual=$Actual
        Status=$(if($Expected -eq $Actual){'PASS'}else{'FAIL'})
    })
}

function Test-Transition([string]$From,[string]$To,[string]$Origin,[string]$Target) {
    $preactive = $Origin -in @('STAGED','PARTIAL_LAUNCH')
    if($From -eq 'DESIGN' -and $To -eq 'STAGED'){return 'Allowed'}
    if($From -eq 'STAGED' -and $To -eq 'PARTIAL_LAUNCH'){return 'Allowed'}
    if($From -eq 'PARTIAL_LAUNCH' -and $To -eq 'ACTIVE'){return 'Allowed'}
    if($From -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $To -eq 'HALT_DECLARED' -and $Origin -eq $From){return 'Allowed'}
    if($From -eq 'HALT_DECLARED' -and $To -eq 'EVIDENCE_FROZEN'){return 'Allowed'}
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'RECOVERY_CANDIDATE' -and $Target -in @('STAGED','ACTIVE')){return 'Allowed'}
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'LAUNCH_ABORTED' -and $preactive -and $Target -eq 'LAUNCH_ABORTED'){return 'Allowed'}
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'RESET_OR_NEW_NETWORK_PENDING' -and $Target -eq 'RESET_OR_NEW_NETWORK_PENDING'){return 'Allowed'}
    if($From -eq 'RECOVERY_CANDIDATE' -and $To -eq 'REQUALIFYING'){return 'Allowed'}
    if($From -eq 'REQUALIFYING' -and $To -eq 'STAGED' -and $preactive -and $Target -eq 'STAGED'){return 'Allowed'}
    if($From -eq 'REQUALIFYING' -and $To -eq 'RESUME_AUTHORIZED' -and $Origin -eq 'ACTIVE' -and $Target -eq 'ACTIVE'){return 'Allowed'}
    if($From -eq 'RESUME_AUTHORIZED' -and $To -eq 'ACTIVE' -and $Origin -eq 'ACTIVE' -and $Target -eq 'ACTIVE'){return 'Allowed'}
    return 'Denied'
}

function Test-Channel([string]$Action,[int]$MatchingChannels) {
    if($Action -in @('HALT_DECLARED','EVIDENCE_FREEZE')){
        if($MatchingChannels -ge 1){return 'AcceptSafety'}
        return 'RejectNoChannel'
    }
    if($Action -in @('ACTIVATE','RECOVERY_CANDIDATE','RETURN_TO_STAGED','RESUME_AUTHORIZED','COHORT_AMENDMENT')){
        if($MatchingChannels -eq 2){return 'AcceptEnable'}
        return 'HoldHalted'
    }
    return 'RejectUnknownAction'
}

function Test-DirectionAuthority([string]$Action,[bool]$OwnerCountersigned) {
    if($Action -in @('RECOVERY_CANDIDATE','LAUNCH_ABORTED')){
        if($OwnerCountersigned){return 'AcceptDirection'}
        return 'RejectMissingOwner'
    }
    return 'NotDirection'
}

function Test-StartupPhase([int]$Phase,[bool]$InternalKeyMismatch,[bool]$SealedPreOpenCopy) {
    if($Phase -eq 1 -and $InternalKeyMismatch){return 'InternalKeysOutOfScope'}
    if($Phase -eq 2 -and -not $SealedPreOpenCopy){return 'RejectNoEvidenceCopy'}
    if($Phase -eq 2 -and $InternalKeyMismatch){return 'CloseUnreadyPreserveEvidence'}
    return 'Pass'
}

$Transitions = @(
    @('R2-INC-001','DESIGN','STAGED','NONE','NONE','Allowed'),
    @('R2-INC-002','STAGED','PARTIAL_LAUNCH','NONE','NONE','Allowed'),
    @('R2-INC-003','PARTIAL_LAUNCH','ACTIVE','NONE','NONE','Allowed'),
    @('R2-INC-004','STAGED','HALT_DECLARED','STAGED','STAGED','Allowed'),
    @('R2-INC-005','PARTIAL_LAUNCH','HALT_DECLARED','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R2-INC-006','ACTIVE','HALT_DECLARED','ACTIVE','ACTIVE','Allowed'),
    @('R2-INC-007','HALT_DECLARED','EVIDENCE_FROZEN','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R2-INC-008','EVIDENCE_FROZEN','LAUNCH_ABORTED','PARTIAL_LAUNCH','LAUNCH_ABORTED','Allowed'),
    @('R2-INC-009','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R2-INC-010','RECOVERY_CANDIDATE','REQUALIFYING','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R2-INC-011','REQUALIFYING','STAGED','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R2-INC-012','REQUALIFYING','RESUME_AUTHORIZED','ACTIVE','ACTIVE','Allowed'),
    @('R2-INC-013','RESUME_AUTHORIZED','ACTIVE','ACTIVE','ACTIVE','Allowed'),
    @('R2-INC-014','REQUALIFYING','RESUME_AUTHORIZED','PARTIAL_LAUNCH','STAGED','Denied'),
    @('R2-INC-015','REQUALIFYING','STAGED','ACTIVE','ACTIVE','Denied'),
    @('R2-INC-016','LAUNCH_ABORTED','DESIGN','PARTIAL_LAUNCH','LAUNCH_ABORTED','Denied'),
    @('R2-INC-017','ACTIVE','PROTOCOL_4','ACTIVE','ACTIVE','Denied')
)
foreach($v in $Transitions){Add-Result $v[0] $v[5] (Test-Transition $v[1] $v[2] $v[3] $v[4])}

Add-Result 'R2-CHAN-001' 'AcceptSafety' (Test-Channel 'HALT_DECLARED' 1)
Add-Result 'R2-CHAN-002' 'AcceptSafety' (Test-Channel 'EVIDENCE_FREEZE' 1)
Add-Result 'R2-CHAN-003' 'HoldHalted' (Test-Channel 'RETURN_TO_STAGED' 1)
Add-Result 'R2-CHAN-004' 'AcceptEnable' (Test-Channel 'RETURN_TO_STAGED' 2)
Add-Result 'R2-CHAN-005' 'HoldHalted' (Test-Channel 'RESUME_AUTHORIZED' 1)
Add-Result 'R2-CHAN-006' 'AcceptEnable' (Test-Channel 'RESUME_AUTHORIZED' 2)
Add-Result 'R2-AUTH-001' 'RejectMissingOwner' (Test-DirectionAuthority 'RECOVERY_CANDIDATE' $false)
Add-Result 'R2-AUTH-002' 'AcceptDirection' (Test-DirectionAuthority 'LAUNCH_ABORTED' $true)

Add-Result 'R2-DOWN-010' 'InternalKeysOutOfScope' (Test-StartupPhase 1 $true $false)
Add-Result 'R2-DOWN-011' 'RejectNoEvidenceCopy' (Test-StartupPhase 2 $false $false)
Add-Result 'R2-DOWN-012' 'CloseUnreadyPreserveEvidence' (Test-StartupPhase 2 $true $true)
Add-Result 'R2-DOWN-013' 'Pass' (Test-StartupPhase 2 $false $true)

$Results | Format-Table -AutoSize
$pass=@($Results|Where-Object Status -eq 'PASS').Count
$fail=@($Results|Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$pass fail=$fail total=$($Results.Count)"
if($fail -gt 0){exit 1}