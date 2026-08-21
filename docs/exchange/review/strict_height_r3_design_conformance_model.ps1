# Vision-Core v1.6-r3 owner design-conformance model
# Non-production review tooling. Imports no Core code and opens no database.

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
    param([string]$From,[string]$To,[string]$Origin='NONE',[string]$Target='NONE')
    $PreActive = $Origin -in @('STAGED','PARTIAL_LAUNCH')
    $ExpectedTarget = if($PreActive){'STAGED'}elseif($Origin -eq 'ACTIVE'){'ACTIVE'}else{'INVALID'}

    if($From -eq 'DESIGN' -and $To -eq 'STAGED'){return 'Allowed'}
    if($From -eq 'STAGED' -and $To -eq 'PARTIAL_LAUNCH'){return 'Allowed'}
    if($From -eq 'PARTIAL_LAUNCH' -and $To -eq 'ACTIVE'){return 'Allowed'}
    if($From -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $To -eq 'HALT_DECLARED'){
        if($Origin -eq $From -and $Target -eq 'UNDECIDED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'HALT_DECLARED' -and $To -eq 'EVIDENCE_FROZEN'){
        if($Origin -in @('STAGED','PARTIAL_LAUNCH','ACTIVE') -and $Target -eq 'UNDECIDED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'RECOVERY_CANDIDATE'){
        if($Target -eq $ExpectedTarget){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'EVIDENCE_FROZEN' -and $To -eq 'LAUNCH_ABORTED'){
        if($PreActive -and $Target -eq 'LAUNCH_ABORTED'){return 'Allowed'}
        return 'Denied'
    }
    if($From -eq 'RECOVERY_CANDIDATE' -and $To -eq 'REQUALIFYING' -and $Target -eq $ExpectedTarget){return 'Allowed'}
    if($From -eq 'REQUALIFYING' -and $To -eq 'STAGED' -and $PreActive -and $Target -eq 'STAGED'){return 'Allowed'}
    if($From -eq 'REQUALIFYING' -and $To -eq 'RESUME_AUTHORIZED' -and $Origin -eq 'ACTIVE' -and $Target -eq 'ACTIVE'){return 'Allowed'}
    if($From -eq 'RESUME_AUTHORIZED' -and $To -eq 'ACTIVE' -and $Origin -eq 'ACTIVE' -and $Target -eq 'ACTIVE'){return 'Allowed'}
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
        [bool]$ReplaySeen=$false,
        [int]$Sequence=5,
        [int]$ExpectedSequence=5,
        [bool]$PriorHashMatch=$true
    )
    if(-not $IcSignatureValid){return 'RejectWrongIc'}
    if(-not $LaunchMatch){return 'RejectWrongLaunch'}
    if(-not $NotExpired){return 'RejectExpired'}
    if($ReplaySeen){return 'RejectReplay'}
    if($Sequence -ne $ExpectedSequence){return 'RejectSequence'}
    if(-not $PriorHashMatch){return 'RejectPriorHash'}

    $Safety = $Action -in @('HALT_DECLARED','EVIDENCE_FREEZE')
    $Direction = $Action -in @('RECOVERY_CANDIDATE','LAUNCH_ABORTED')
    $Enable = $Action -in @('ACTIVATE','RETURN_TO_STAGED','RESUME_AUTHORIZED','COHORT_AMENDMENT')
    if($Safety){
        if($AuthenticatedChannels -lt 1){return 'RejectNoChannel'}
        if($AuthenticatedChannels -ge 2 -and -not $MatchingHashes){return 'AcceptSafetyInvestigateConflict'}
        return 'AcceptSafety'
    }
    if($Direction -or $Enable){
        if($AuthenticatedChannels -ne 2 -or -not $MatchingHashes){return 'HoldHalted'}
    }
    if($Direction){
        if(-not $OwnerSignatureValid){return 'RejectMissingOwner'}
        return 'AcceptDirection'
    }
    if($Enable){return 'AcceptEnable'}
    return 'RejectUnknownAction'
}

function Test-EvidenceCopy {
    param(
        [bool]$SignedPolicy=$true,
        [bool]$CanonicalDistinctPath=$true,
        [bool]$DistinctPhysicalVolume=$true,
        [uint64]$SourceBytes=1000,
        [uint64]$FreeBytes=1400,
        [uint64]$MinimumFreeBefore=1300,
        [uint64]$ReserveAfter=300,
        [uint64]$ProjectedAttempts=1,
        [uint64]$MaximumAttempts=2,
        [uint64]$ProjectedRetainedBytes=1000,
        [uint64]$MaximumRetainedBytes=2000,
        [bool]$AttemptIdUnique=$true,
        [bool]$IncompleteMarkerFlushed=$true,
        [bool]$SourceStable=$true,
        [bool]$CopyManifestMatches=$true,
        [bool]$CompleteMarkerDurable=$true
    )
    if(-not $SignedPolicy){return 'RejectUnsignedPolicy'}
    if(-not $CanonicalDistinctPath){return 'RejectPathAliasOrNesting'}
    if(-not $DistinctPhysicalVolume){return 'RejectSameVolume'}
    if($SourceBytes -gt ([uint64]::MaxValue - $ReserveAfter)){return 'RejectCapacityOverflow'}
    if($MinimumFreeBefore -lt ($SourceBytes + $ReserveAfter)){return 'RejectUnsafeCapacityPolicy'}
    if($MaximumAttempts -lt 1 -or $MaximumRetainedBytes -lt $SourceBytes){return 'RejectUnsafeCapacityPolicy'}
    if($FreeBytes -lt $MinimumFreeBefore){return 'RejectInsufficientCapacity'}
    if($ProjectedAttempts -gt $MaximumAttempts -or $ProjectedRetainedBytes -gt $MaximumRetainedBytes){return 'RejectRetentionCeiling'}
    if(-not $AttemptIdUnique){return 'RejectAttemptReuse'}
    if(-not $IncompleteMarkerFlushed){return 'RejectMissingIncompleteMarker'}
    if(-not $SourceStable -or -not $CopyManifestMatches){return 'PreserveIncompleteHalt'}
    if(-not $CompleteMarkerDurable){return 'RejectIncompleteAttempt'}
    return 'EvidenceCopyComplete'
}

function Test-Retention {
    param(
        [string]$AttemptState,
        [bool]$IncidentRelated=$false,
        [bool]$SignedBackupReferencesAttempt=$false,
        [bool]$MinimumRetentionMet=$false,
        [bool]$OwnerAuthorizedOfflineDestruction=$false
    )
    if($IncidentRelated){return 'RetainIncidentEvidence'}
    if($AttemptState -ne 'COMPLETE'){return 'RetainIncompleteEvidence'}
    if(-not $SignedBackupReferencesAttempt){return 'RetainNotSuperseded'}
    if(-not $MinimumRetentionMet){return 'RetainMinimumPeriod'}
    if(-not $OwnerAuthorizedOfflineDestruction){return 'RetainNoDestructionAuthority'}
    return 'EligibleForOfflineDestruction'
}

function Test-StartupPhase2 {
    param([string]$EvidenceCopyResult,[bool]$RecoveryWritesRecorded=$true,[bool]$SchemaAndKeysValid=$true)
    if($EvidenceCopyResult -ne 'EvidenceCopyComplete'){return 'RejectBeforeOpen'}
    if(-not $RecoveryWritesRecorded){return 'CloseUnreadyUnrecordedRecovery'}
    if(-not $SchemaAndKeysValid){return 'CloseUnreadyPreserveEvidence'}
    return 'Ready'
}

function Test-RolloutPhase4([int[]]$CompletedVectors) {
    foreach($id in 1..12){if($id -notin $CompletedVectors){return "MissingDOWN$id"}}
    return 'CompleteDOWN001Through012'
}

$Edges = @(
    @('R3-EDGE-001','STAGED','HALT_DECLARED','STAGED','UNDECIDED','Allowed'),
    @('R3-EDGE-002','PARTIAL_LAUNCH','HALT_DECLARED','PARTIAL_LAUNCH','UNDECIDED','Allowed'),
    @('R3-EDGE-003','ACTIVE','HALT_DECLARED','ACTIVE','UNDECIDED','Allowed'),
    @('R3-EDGE-004','HALT_DECLARED','EVIDENCE_FROZEN','PARTIAL_LAUNCH','UNDECIDED','Allowed'),
    @('R3-EDGE-005','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R3-EDGE-006','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','ACTIVE','ACTIVE','Allowed'),
    @('R3-EDGE-007','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','PARTIAL_LAUNCH','ACTIVE','Denied'),
    @('R3-EDGE-008','EVIDENCE_FROZEN','RECOVERY_CANDIDATE','ACTIVE','STAGED','Denied'),
    @('R3-EDGE-009','REQUALIFYING','STAGED','PARTIAL_LAUNCH','STAGED','Allowed'),
    @('R3-EDGE-010','REQUALIFYING','RESUME_AUTHORIZED','ACTIVE','ACTIVE','Allowed'),
    @('R3-EDGE-011','REQUALIFYING','RESUME_AUTHORIZED','PARTIAL_LAUNCH','STAGED','Denied'),
    @('R3-EDGE-012','REQUALIFYING','STAGED','ACTIVE','ACTIVE','Denied'),
    @('R3-EDGE-013','ACTIVE','PROTOCOL_4','ACTIVE','ACTIVE','Denied')
)
foreach($v in $Edges){Add-Result $v[0] 'state' $v[5] (Test-StateEdge $v[1] $v[2] $v[3] $v[4])}

Add-Result 'R3-DIR-001' 'directive' 'AcceptSafety' (Test-Directive 'HALT_DECLARED' 1 $true)
Add-Result 'R3-DIR-002' 'directive' 'AcceptSafetyInvestigateConflict' (Test-Directive 'HALT_DECLARED' 2 $false)
Add-Result 'R3-DIR-003' 'directive' 'HoldHalted' (Test-Directive 'RETURN_TO_STAGED' 2 $false)
Add-Result 'R3-DIR-004' 'directive' 'RejectMissingOwner' (Test-Directive 'RECOVERY_CANDIDATE' 2 $true $true $false)
Add-Result 'R3-DIR-005' 'directive' 'AcceptDirection' (Test-Directive 'RECOVERY_CANDIDATE' 2 $true $true $true)
Add-Result 'R3-DIR-006' 'directive' 'RejectWrongIc' (Test-Directive 'HALT_DECLARED' 1 $true $false)
Add-Result 'R3-DIR-007' 'directive' 'RejectWrongLaunch' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $false)
Add-Result 'R3-DIR-008' 'directive' 'RejectExpired' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $false)
Add-Result 'R3-DIR-009' 'directive' 'RejectReplay' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $true $true)
Add-Result 'R3-DIR-010' 'directive' 'RejectSequence' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $true $false 6 5)
Add-Result 'R3-DIR-011' 'directive' 'RejectPriorHash' (Test-Directive 'HALT_DECLARED' 1 $true $true $false $true $true $false 5 5 $false)

Add-Result 'R3-COPY-001' 'evidence' 'EvidenceCopyComplete' (Test-EvidenceCopy)
Add-Result 'R3-COPY-002' 'evidence' 'RejectUnsignedPolicy' (Test-EvidenceCopy $false)
Add-Result 'R3-COPY-003' 'evidence' 'RejectPathAliasOrNesting' (Test-EvidenceCopy $true $false)
Add-Result 'R3-COPY-004' 'evidence' 'RejectSameVolume' (Test-EvidenceCopy $true $true $false)
Add-Result 'R3-COPY-005' 'evidence' 'RejectUnsafeCapacityPolicy' (Test-EvidenceCopy $true $true $true 1000 1400 1200 300)
Add-Result 'R3-COPY-006' 'evidence' 'RejectInsufficientCapacity' (Test-EvidenceCopy $true $true $true 1000 1200 1300 300)
Add-Result 'R3-COPY-007' 'evidence' 'RejectRetentionCeiling' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 3 2)
Add-Result 'R3-COPY-008' 'evidence' 'RejectRetentionCeiling' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 1 2 2100 2000)
Add-Result 'R3-COPY-009' 'evidence' 'RejectAttemptReuse' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 1 2 1000 2000 $false)
Add-Result 'R3-COPY-010' 'evidence' 'RejectMissingIncompleteMarker' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 1 2 1000 2000 $true $false)
Add-Result 'R3-COPY-011' 'evidence' 'PreserveIncompleteHalt' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 1 2 1000 2000 $true $true $false)
Add-Result 'R3-COPY-012' 'evidence' 'PreserveIncompleteHalt' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 1 2 1000 2000 $true $true $true $false)
Add-Result 'R3-COPY-013' 'evidence' 'RejectIncompleteAttempt' (Test-EvidenceCopy $true $true $true 1000 1400 1300 300 1 2 1000 2000 $true $true $true $true $false)
Add-Result 'R3-COPY-014' 'evidence' 'RejectCapacityOverflow' (Test-EvidenceCopy $true $true $true ([uint64]::MaxValue) ([uint64]::MaxValue) ([uint64]::MaxValue) 1)

Add-Result 'R3-RET-001' 'retention' 'RetainIncompleteEvidence' (Test-Retention 'INCOMPLETE')
Add-Result 'R3-RET-002' 'retention' 'RetainIncidentEvidence' (Test-Retention 'COMPLETE' $true)
Add-Result 'R3-RET-003' 'retention' 'RetainNotSuperseded' (Test-Retention 'COMPLETE')
Add-Result 'R3-RET-004' 'retention' 'RetainMinimumPeriod' (Test-Retention 'COMPLETE' $false $true)
Add-Result 'R3-RET-005' 'retention' 'RetainNoDestructionAuthority' (Test-Retention 'COMPLETE' $false $true $true)
Add-Result 'R3-RET-006' 'retention' 'EligibleForOfflineDestruction' (Test-Retention 'COMPLETE' $false $true $true $true)

Add-Result 'R3-DOWN-011A' 'startup' 'Ready' (Test-StartupPhase2 'EvidenceCopyComplete')
Add-Result 'R3-DOWN-011B' 'startup' 'RejectBeforeOpen' (Test-StartupPhase2 'RejectIncompleteAttempt')
Add-Result 'R3-DOWN-011C' 'startup' 'CloseUnreadyUnrecordedRecovery' (Test-StartupPhase2 'EvidenceCopyComplete' $false)
Add-Result 'R3-DOWN-012' 'startup' 'CloseUnreadyPreserveEvidence' (Test-StartupPhase2 'EvidenceCopyComplete' $true $false)
Add-Result 'R3-ROLL-001' 'rollout' 'CompleteDOWN001Through012' (Test-RolloutPhase4 (1..12))
Add-Result 'R3-ROLL-002' 'rollout' 'MissingDOWN10' (Test-RolloutPhase4 (1..9))

$Results | Format-Table -AutoSize
$PassCount=@($Results|Where-Object Status -eq 'PASS').Count
$FailCount=@($Results|Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$PassCount fail=$FailCount total=$($Results.Count)"
if($FailCount -gt 0){exit 1}
