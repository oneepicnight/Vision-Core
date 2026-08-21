param(
    [Parameter(Mandatory=$true)]
    [string]$DocsRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$results = [System.Collections.Generic.List[object]]::new()

function Add-Result([string]$Id,[string]$Area,[string]$Expected,[string]$Actual,[string]$Detail='') {
    $results.Add([pscustomobject]@{
        Vector=$Id; Area=$Area; Expected=$Expected; Actual=$Actual
        Status=$(if($Expected -ceq $Actual){'PASS'}else{'FAIL'}); Detail=$Detail
    })
}

function Test-State([string]$From,[string]$To,[string]$Origin,[string]$Target) {
    $pre = $Origin -in @('STAGED','PARTIAL_LAUNCH')
    $derived = if($pre){'STAGED'}elseif($Origin -ceq 'ACTIVE'){'ACTIVE'}else{'INVALID'}
    if($From -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $To -ceq 'HALT_DECLARED') {
        return $(if($Origin -ceq $From -and $Target -ceq 'UNDECIDED'){'Allowed'}else{'Denied'})
    }
    if($From -ceq 'HALT_DECLARED' -and $To -ceq 'EVIDENCE_FROZEN') {
        return $(if($Origin -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $Target -ceq 'UNDECIDED'){'Allowed'}else{'Denied'})
    }
    if($From -ceq 'EVIDENCE_FROZEN' -and $To -ceq 'RECOVERY_CANDIDATE') {
        return $(if($Target -ceq $derived){'Allowed'}else{'Denied'})
    }
    if($From -ceq 'EVIDENCE_FROZEN' -and $To -ceq 'LAUNCH_ABORTED') {
        return $(if($pre -and $Target -ceq 'LAUNCH_ABORTED'){'Allowed'}else{'Denied'})
    }
    if($From -ceq 'REQUALIFYING' -and $To -ceq 'STAGED') {
        return $(if($pre -and $Target -ceq 'STAGED'){'Allowed'}else{'Denied'})
    }
    if($From -ceq 'REQUALIFYING' -and $To -ceq 'RESUME_AUTHORIZED') {
        return $(if($Origin -ceq 'ACTIVE' -and $Target -ceq 'ACTIVE'){'Allowed'}else{'Denied'})
    }
    if($From -ceq 'ACTIVE' -and $To -ceq 'PROTOCOL_4'){return 'Denied'}
    return 'Denied'
}

function Test-Directive {
    param(
        [string]$Action,[int]$Channels,[bool]$HashesMatch,
        [bool]$IcValid=$true,[bool]$OwnerValid=$true,[bool]$LaunchValid=$true,
        [bool]$Fresh=$true,[bool]$SequenceValid=$true,[bool]$PriorHashValid=$true
    )
    if(-not $IcValid){return 'RejectWrongKey'}
    if(-not $LaunchValid){return 'RejectWrongLaunch'}
    if(-not $Fresh){return 'RejectReplayOrExpiry'}
    if(-not $SequenceValid){return 'RejectSequence'}
    if(-not $PriorHashValid){return 'RejectPriorHash'}
    $safety=$Action -in @('HALT_DECLARED','EVIDENCE_FREEZE')
    $direction=$Action -in @('RECOVERY_CANDIDATE','LAUNCH_ABORTED')
    $enable=$Action -in @('ACTIVATE','RETURN_TO_STAGED','RESUME_AUTHORIZED','COHORT_AMENDMENT')
    if($safety){
        if($Channels -lt 1){return 'RejectNoChannel'}
        if($Channels -ge 2 -and -not $HashesMatch){return 'AcceptSafetyInvestigateConflict'}
        return 'AcceptSafety'
    }
    if(($direction -or $enable) -and ($Channels -ne 2 -or -not $HashesMatch)){return 'HoldHalted'}
    if($direction -and -not $OwnerValid){return 'RejectMissingOwner'}
    if($direction){return 'AcceptDirection'}
    if($enable){return 'AcceptEnable'}
    return 'RejectUnknown'
}

function Test-CopyGate {
    param(
        [bool]$Signed=$true,[bool]$SafePath=$true,[bool]$SeparateVolume=$true,
        [bool]$CapacityArithmetic=$true,[bool]$ActualFreeSufficient=$true,
        [bool]$WithinCeilings=$true,[bool]$UniqueAttempt=$true,
        [bool]$IncompleteDurable=$true,[bool]$SourceStable=$true,
        [bool]$DestinationMatches=$true,[bool]$CompleteDurable=$true
    )
    if(-not $Signed){return 'RejectUnsigned'}
    if(-not $SafePath){return 'RejectPath'}
    if(-not $SeparateVolume){return 'RejectSameVolume'}
    if(-not $CapacityArithmetic){return 'RejectCapacity'}
    if(-not $ActualFreeSufficient){return 'RejectFreeBytes'}
    if(-not $WithinCeilings){return 'RejectCeiling'}
    if(-not $UniqueAttempt){return 'RejectAttempt'}
    if(-not $IncompleteDurable){return 'RejectIncompleteMarker'}
    if(-not $SourceStable){return 'PreserveIncomplete'}
    if(-not $DestinationMatches){return 'PreserveIncomplete'}
    if(-not $CompleteDurable){return 'RejectCompleteMarker'}
    return 'EligibleForQuarantineOpen'
}

function Test-Retention([string]$State,[bool]$Incident,[bool]$BackupBinds,[bool]$MinimumMet,[bool]$OwnerOffline) {
    if($Incident){return 'RetainIncident'}
    if($State -cne 'COMPLETE'){return 'RetainIncomplete'}
    if(-not $BackupBinds){return 'RetainNotSuperseded'}
    if(-not $MinimumMet){return 'RetainMinimum'}
    if(-not $OwnerOffline){return 'RetainNoAuthority'}
    return 'OfflineDestructionEligible'
}

# Origin/target and directive attacks.
$edges=@(
 @('IND-EDGE-001','STAGED','HALT_DECLARED','STAGED','UNDECIDED','Allowed'),
 @('IND-EDGE-002','PARTIAL_LAUNCH','HALT_DECLARED','PARTIAL_LAUNCH','UNDECIDED','Allowed'),
 @('IND-EDGE-003','ACTIVE','HALT_DECLARED','ACTIVE','UNDECIDED','Allowed'),
 @('IND-EDGE-004','HALT_DECLARED','EVIDENCE_FROZEN','PARTIAL_LAUNCH','UNDECIDED','Allowed'),
 @('IND-EDGE-005','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','STAGED','Allowed'),
 @('IND-EDGE-006','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','ACTIVE','ACTIVE','Allowed'),
 @('IND-EDGE-007','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','ACTIVE','Denied'),
 @('IND-EDGE-008','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','ACTIVE','STAGED','Denied'),
 @('IND-EDGE-009','EVIDENCE_FROZEN','LAUNCH_ABORTED','PARTIAL_LAUNCH','LAUNCH_ABORTED','Allowed'),
 @('IND-EDGE-010','EVIDENCE_FROZEN','LAUNCH_ABORTED','ACTIVE','LAUNCH_ABORTED','Denied'),
 @('IND-EDGE-011','REQUALIFYING','STAGED','PARTIAL_LAUNCH','STAGED','Allowed'),
 @('IND-EDGE-012','REQUALIFYING','STAGED','ACTIVE','ACTIVE','Denied'),
 @('IND-EDGE-013','REQUALIFYING','RESUME_AUTHORIZED','ACTIVE','ACTIVE','Allowed'),
 @('IND-EDGE-014','REQUALIFYING','RESUME_AUTHORIZED','PARTIAL_LAUNCH','STAGED','Denied'),
 @('IND-EDGE-015','ACTIVE','PROTOCOL_4','ACTIVE','ACTIVE','Denied')
)
foreach($v in $edges){Add-Result $v[0] 'state' $v[5] (Test-State $v[1] $v[2] $v[3] $v[4])}

Add-Result 'IND-DIR-001' 'directive' 'AcceptSafety' (Test-Directive 'HALT_DECLARED' 1 $true)
Add-Result 'IND-DIR-002' 'directive' 'AcceptSafetyInvestigateConflict' (Test-Directive 'HALT_DECLARED' 2 $false)
Add-Result 'IND-DIR-003' 'directive' 'HoldHalted' (Test-Directive 'RETURN_TO_STAGED' 2 $false)
Add-Result 'IND-DIR-004' 'directive' 'RejectMissingOwner' (Test-Directive 'RECOVERY_CANDIDATE' 2 $true $true $false)
Add-Result 'IND-DIR-005' 'directive' 'RejectWrongKey' (Test-Directive 'HALT_DECLARED' 1 $true $false)
Add-Result 'IND-DIR-006' 'directive' 'RejectWrongLaunch' (Test-Directive 'HALT_DECLARED' 1 $true $true $true $false)
Add-Result 'IND-DIR-007' 'directive' 'RejectReplayOrExpiry' (Test-Directive 'HALT_DECLARED' 1 $true $true $true $true $false)
Add-Result 'IND-DIR-008' 'directive' 'RejectSequence' (Test-Directive 'HALT_DECLARED' 1 $true $true $true $true $true $false)
Add-Result 'IND-DIR-009' 'directive' 'RejectPriorHash' (Test-Directive 'HALT_DECLARED' 1 $true $true $true $true $true $true $false)
Add-Result 'IND-DIR-010' 'directive' 'AcceptDirection' (Test-Directive 'RECOVERY_CANDIDATE' 2 $true)
Add-Result 'IND-DIR-011' 'directive' 'AcceptEnable' (Test-Directive 'RETURN_TO_STAGED' 2 $true)

# Startup copy and retention attacks under the intended r3 guard model.
Add-Result 'IND-COPY-001' 'copy' 'EligibleForQuarantineOpen' (Test-CopyGate)
Add-Result 'IND-COPY-002' 'copy' 'RejectUnsigned' (Test-CopyGate $false)
Add-Result 'IND-COPY-003' 'copy' 'RejectPath' (Test-CopyGate $true $false)
Add-Result 'IND-COPY-004' 'copy' 'RejectSameVolume' (Test-CopyGate $true $true $false)
Add-Result 'IND-COPY-005' 'copy' 'RejectCapacity' (Test-CopyGate $true $true $true $false)
Add-Result 'IND-COPY-006' 'copy' 'RejectFreeBytes' (Test-CopyGate $true $true $true $true $false)
Add-Result 'IND-COPY-007' 'copy' 'RejectCeiling' (Test-CopyGate $true $true $true $true $true $false)
Add-Result 'IND-COPY-008' 'copy' 'RejectAttempt' (Test-CopyGate $true $true $true $true $true $true $false)
Add-Result 'IND-COPY-009' 'copy' 'RejectIncompleteMarker' (Test-CopyGate $true $true $true $true $true $true $true $false)
Add-Result 'IND-COPY-010' 'copy' 'PreserveIncomplete' (Test-CopyGate $true $true $true $true $true $true $true $true $false)
Add-Result 'IND-COPY-011' 'copy' 'PreserveIncomplete' (Test-CopyGate $true $true $true $true $true $true $true $true $true $false)
Add-Result 'IND-COPY-012' 'copy' 'RejectCompleteMarker' (Test-CopyGate $true $true $true $true $true $true $true $true $true $true $false)

Add-Result 'IND-RET-001' 'retention' 'RetainIncomplete' (Test-Retention 'INCOMPLETE' $false $false $false $false)
Add-Result 'IND-RET-002' 'retention' 'RetainIncident' (Test-Retention 'COMPLETE' $true $true $true $true)
Add-Result 'IND-RET-003' 'retention' 'RetainNotSuperseded' (Test-Retention 'COMPLETE' $false $false $true $true)
Add-Result 'IND-RET-004' 'retention' 'RetainMinimum' (Test-Retention 'COMPLETE' $false $true $false $true)
Add-Result 'IND-RET-005' 'retention' 'RetainNoAuthority' (Test-Retention 'COMPLETE' $false $true $true $false)
Add-Result 'IND-RET-006' 'retention' 'OfflineDestructionEligible' (Test-Retention 'COMPLETE' $false $true $true $true)

# Normative-text integration attacks.
$adr=Get-Content -LiteralPath (Join-Path $DocsRoot 'DECISIONS\0016_strict_parent_relative_height.md') -Raw
$consensus=Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md') -Raw
$downgrade=Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md') -Raw
$rollout=Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md') -Raw

Add-Result 'IND-DOC-001' 'authority' 'R3' $(if($rollout -match 'mechanical downgrade prevention r3'){'R3'}else{'R2'}) 'rollout governing downgrade document'
Add-Result 'IND-DOC-002' 'authority' 'R3' $(if($rollout -match 'incident response runbook r3'){'R3'}else{'R2'}) 'rollout governing incident document'
Add-Result 'IND-DOC-003' 'authority' 'R3' $(if($consensus -match '\[Downgrade Prevention r3\]'){'R3'}else{'R2'}) 'consensus governing downgrade document'
Add-Result 'IND-DOC-004' 'authority' 'R3' $(if($consensus -match '\[Incident Response Runbook r3\]'){'R3'}else{'R2'}) 'consensus governing incident document'
Add-Result 'IND-DOC-005' 'authority' 'R3' $(if($adr -match 'r3 downgrade document'){'R3'}else{'R2'}) 'ADR normative downgrade document'
Add-Result 'IND-DOC-006' 'capacity' 'Present' $(if($downgrade -match 'metadata.{0,80}(budget|overhead)|filesystem.{0,80}(allocation|overhead)'){'Present'}else{'Absent'}) 'capacity equation includes evidence metadata/filesystem overhead'
Add-Result 'IND-DOC-007' 'capacity' 'Present' $(if($downgrade -match 'post-copy.{0,120}(actual free|free bytes).{0,120}reserve'){'Present'}else{'Absent'}) 'actual post-copy reserve is checked before quarantine open'
Add-Result 'IND-DOC-008' 'durability' 'Present' $(if($downgrade -match 'rename.{0,160}(parent directory|directory metadata|containing directory).{0,100}flush'){'Present'}else{'Absent'}) 'final complete-marker rename is durably committed'
Add-Result 'IND-DOC-009' 'rollout' 'Required001Through012' $(if($rollout -match 'DOWN-001` through `DOWN-012'){'Required001Through012'}else{'Incomplete'})
Add-Result 'IND-DOC-010' 'rollout' 'CannotPass001Through009' $(if($rollout -match 'DOWN-001` through `DOWN-012` must pass'){'CannotPass001Through009'}else{'Ambiguous'})

$results | Format-Table -AutoSize -Wrap
$pass=@($results|Where-Object Status -ceq 'PASS').Count
$fail=@($results|Where-Object Status -ceq 'FAIL').Count
"SUMMARY pass=$pass fail=$fail total=$($results.Count)"
if($fail -gt 0){exit 1}
