# Vision-Core v1.6-r5 owner design-conformance model
# Non-production review tooling. Imports no Core code and opens no database.

param(
    [string]$DocsRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
)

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

function Test-R4EvidenceCopyGate {
    param(
        [bool]$R3AuthorityChain=$true,
        [bool]$OverheadBudgetBounded=$true,
        [bool]$CheckedArithmetic=$true,
        [bool]$PreCopyCapacitySufficient=$true,
        [bool]$SourceStable=$true,
        [bool]$CopyManifestMatches=$true,
        [bool]$RenameAndDirectoryDurable=$true,
        [bool]$FinalMarkerReopenValid=$true,
        [bool]$PostCopyReserveSatisfied=$true,
        [bool]$ActualAttemptWithinBudget=$true,
        [bool]$RetainedCountWithinCeiling=$true,
        [bool]$RetainedAllocatedBytesWithinCeiling=$true
    )
    if(-not $R3AuthorityChain){return 'RejectStaleAuthority'}
    if(-not $OverheadBudgetBounded){return 'RejectUnboundedOverhead'}
    if(-not $CheckedArithmetic){return 'RejectCapacityOverflow'}
    if(-not $PreCopyCapacitySufficient){return 'RejectInsufficientCapacity'}
    if(-not $SourceStable){return 'PreserveIncompleteSourceChanged'}
    if(-not $CopyManifestMatches){return 'PreserveIncompleteCopyMismatch'}
    if(-not $RenameAndDirectoryDurable){return 'PreserveIncompleteRenameDurability'}
    if(-not $FinalMarkerReopenValid){return 'PreserveIncompleteFinalMarker'}
    if(-not $PostCopyReserveSatisfied){return 'PreserveIncompletePostCopyReserve'}
    if(-not $ActualAttemptWithinBudget){return 'PreserveIncompleteAttemptBudget'}
    if(-not $RetainedCountWithinCeiling){return 'PreserveIncompleteRetainedCount'}
    if(-not $RetainedAllocatedBytesWithinCeiling){return 'PreserveIncompleteRetainedBytes'}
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

Add-Result 'R4-COPY-001' 'evidence' 'EvidenceCopyComplete' (Test-R4EvidenceCopyGate)
Add-Result 'R4-COPY-002' 'evidence' 'RejectStaleAuthority' (Test-R4EvidenceCopyGate -R3AuthorityChain $false)
Add-Result 'R4-COPY-003' 'evidence' 'RejectUnboundedOverhead' (Test-R4EvidenceCopyGate -OverheadBudgetBounded $false)
Add-Result 'R4-COPY-004' 'evidence' 'RejectCapacityOverflow' (Test-R4EvidenceCopyGate -CheckedArithmetic $false)
Add-Result 'R4-COPY-005' 'evidence' 'RejectInsufficientCapacity' (Test-R4EvidenceCopyGate -PreCopyCapacitySufficient $false)
Add-Result 'R4-COPY-006' 'evidence' 'PreserveIncompleteSourceChanged' (Test-R4EvidenceCopyGate -SourceStable $false)
Add-Result 'R4-COPY-007' 'evidence' 'PreserveIncompleteCopyMismatch' (Test-R4EvidenceCopyGate -CopyManifestMatches $false)
Add-Result 'R4-COPY-008' 'evidence' 'PreserveIncompleteRenameDurability' (Test-R4EvidenceCopyGate -RenameAndDirectoryDurable $false)
Add-Result 'R4-COPY-009' 'evidence' 'PreserveIncompleteFinalMarker' (Test-R4EvidenceCopyGate -FinalMarkerReopenValid $false)
Add-Result 'R4-COPY-010' 'evidence' 'PreserveIncompletePostCopyReserve' (Test-R4EvidenceCopyGate -PostCopyReserveSatisfied $false)
Add-Result 'R4-COPY-011' 'evidence' 'PreserveIncompleteAttemptBudget' (Test-R4EvidenceCopyGate -ActualAttemptWithinBudget $false)
Add-Result 'R4-COPY-012' 'evidence' 'PreserveIncompleteRetainedCount' (Test-R4EvidenceCopyGate -RetainedCountWithinCeiling $false)
Add-Result 'R4-COPY-013' 'evidence' 'PreserveIncompleteRetainedBytes' (Test-R4EvidenceCopyGate -RetainedAllocatedBytesWithinCeiling $false)

$Adr = Get-Content -LiteralPath (Join-Path $DocsRoot 'DECISIONS\0016_strict_parent_relative_height.md') -Raw
$Consensus = Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md') -Raw
$Downgrade = Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md') -Raw
$Rollout = Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md') -Raw
$HistoricalRollout = Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md') -Raw
$Index = Get-Content -LiteralPath (Join-Path $DocsRoot 'exchange\README.md') -Raw
$R5ManifestPath = Join-Path $DocsRoot 'exchange\review\VISION_STRICT_HEIGHT_V1_6_R5_REVIEW_INPUT_SHA256.txt'
$R5Manifest = if(Test-Path -LiteralPath $R5ManifestPath){Get-Content -LiteralPath $R5ManifestPath -Raw}else{''}

Add-Result 'R4-AUTH-001' 'authority' 'R3' $(if($Adr -match 'r3 downgrade document is normative'){'R3'}else{'STALE'})
Add-Result 'R4-AUTH-002' 'authority' 'R3' $(if($Consensus -match '\[Downgrade Prevention r3\]'){'R3'}else{'STALE'})
Add-Result 'R4-AUTH-003' 'authority' 'R3' $(if($Consensus -match '\[Incident Response Runbook r3\]'){'R3'}else{'STALE'})
Add-Result 'R4-AUTH-004' 'authority' 'R3' $(if($Rollout -match 'mechanical downgrade prevention r3'){'R3'}else{'STALE'})
Add-Result 'R4-AUTH-005' 'authority' 'R3' $(if($Rollout -match 'incident response runbook r3'){'R3'}else{'STALE'})
Add-Result 'R4-CAP-001' 'capacity' 'Present' $(if($Downgrade -match 'maximum_evidence_metadata_bytes_per_attempt'){'Present'}else{'Absent'})
Add-Result 'R4-CAP-002' 'capacity' 'Present' $(if($Downgrade -match 'filesystem_overhead_budget_bytes_per_attempt'){'Present'}else{'Absent'})
Add-Result 'R4-CAP-003' 'capacity' 'Present' $(if($Downgrade -match 'actual_post_copy_free_bytes >= minimum_reserve_bytes_after_copy'){'Present'}else{'Absent'})
Add-Result 'R4-CAP-004' 'capacity' 'Present' $(if($Downgrade -match 'actual_retained_allocated_bytes <= maximum_retained_allocated_bytes'){'Present'}else{'Absent'})
Add-Result 'R4-DUR-001' 'durability' 'Present' $(if($Downgrade -match '(?s)reviewed.{0,40}directory/rename durability'){'Present'}else{'Absent'})
Add-Result 'R4-DUR-002' 'durability' 'Present' $(if($Downgrade -match 'reopens the final marker'){'Present'}else{'Absent'})
Add-Result 'R4-DUR-003' 'durability' 'Present' $(if($Downgrade -match 'filename alone'){'Present'}else{'Absent'})

$HistoricalClaimsR2 = $HistoricalRollout -match 'governed by three normative documents' -and $HistoricalRollout -match 'downgrade prevention r2' -and $HistoricalRollout -match 'incident response runbook r2'
$GenericLegacyLink = $Index -match '\[Strict-height rollout and recovery plan v1\.6\]\(VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN\.md\)'
Add-Result 'R5-AUTH-001' 'authority' 'CurrentR3' $(if($Index -match '\[Current normative strict-height rollout and recovery plan v1\.6-r3\]\(VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3\.md\)'){'CurrentR3'}else{'Missing'})
Add-Result 'R5-AUTH-002' 'authority' 'NoGenericLegacyLink' $(if($GenericLegacyLink){'GenericLegacyLink'}else{'NoGenericLegacyLink'})
Add-Result 'R5-AUTH-003' 'authority' 'HistoricalNonGoverning' $(if($Index -match '\[Historical/non-governing strict-height rollout and recovery plan v1\.6-r2\]\(VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN\.md\)'){'HistoricalNonGoverning'}else{'Missing'})
Add-Result 'R5-AUTH-004' 'authority' 'HistoricalNonGoverning' $(if($Index -match '\[Historical/non-governing strict-height downgrade prevention v1\.6-r2\]' -and $Index -match '\[Historical/non-governing strict-height incident response runbook v1\.6-r2\]'){'HistoricalNonGoverning'}else{'Missing'})
Add-Result 'R5-AUTH-005' 'authority' 'HistoricalPreservedNotGoverning' $(if($HistoricalClaimsR2 -and -not $GenericLegacyLink){'HistoricalPreservedNotGoverning'}else{'SplitAuthority'})
Add-Result 'R5-AUTH-006' 'authority' 'HistoricalNonGoverning' $(if($Adr -match 'historical/non-governing v1\.6-r2 rollout and recovery plan'){'HistoricalNonGoverning'}else{'Missing'})
Add-Result 'R5-MAN-001' 'manifest' 'Indexed' $(if($R5Manifest -match '  docs/exchange/README\.md'){'Indexed'}else{'Missing'})
Add-Result 'R5-MAN-002' 'manifest' 'Indexed' $(if($R5Manifest -match '  docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN\.md'){'Indexed'}else{'Missing'})

$Results | Format-Table -AutoSize
$PassCount=@($Results|Where-Object Status -eq 'PASS').Count
$FailCount=@($Results|Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$PassCount fail=$FailCount total=$($Results.Count)"
if($FailCount -gt 0){exit 1}
