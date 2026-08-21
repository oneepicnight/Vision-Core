# Vision-Core v1.6-r4 fresh independent adversarial model.
# Review-only: reads documentation, opens no database, and imports no Core code.

param(
    [Parameter(Mandatory=$true)]
    [string]$DocsRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Results = [System.Collections.Generic.List[object]]::new()

function Add-Check {
    param([string]$Id,[string]$Area,[string]$Expected,[string]$Actual)
    $Results.Add([pscustomobject]@{
        Vector=$Id; Area=$Area; Expected=$Expected; Actual=$Actual
        Status=$(if($Expected -eq $Actual){'PASS'}else{'FAIL'})
    })
}

function Test-CapacityGate {
    param(
        [bool]$SignedPolicy=$true,
        [bool]$ValidAllocationUnit=$true,
        [bool]$ReviewedAllocationAdapter=$true,
        [bool]$CheckedArithmetic=$true,
        [bool]$SupportedFileStates=$true,
        [bool]$SourceStable=$true,
        [bool]$MetadataWithinBudget=$true,
        [bool]$FilesystemOverheadWithinBudget=$true,
        [bool]$ContinuousReserve=$true,
        [bool]$PostCopyReserve=$true,
        [bool]$AttemptAllocationWithinBudget=$true,
        [bool]$RetainedCountWithinCeiling=$true,
        [bool]$RetainedAllocationWithinCeiling=$true,
        [bool]$DestinationManifestExact=$true
    )
    if(-not $SignedPolicy){return 'RejectUnsignedPolicy'}
    if(-not $ValidAllocationUnit){return 'RejectInvalidAllocationUnit'}
    if(-not $ReviewedAllocationAdapter){return 'RejectUnreviewedOrAmbiguousAllocation'}
    if(-not $CheckedArithmetic){return 'RejectOverflowOrUnitConversion'}
    if(-not $SupportedFileStates){return 'RejectUnboundedSparseCompressionOrFilesystem'}
    if(-not $SourceStable){return 'IncompleteSourceChanged'}
    if(-not $MetadataWithinBudget){return 'IncompleteMetadataBudgetExceeded'}
    if(-not $FilesystemOverheadWithinBudget){return 'IncompleteFilesystemBudgetExceeded'}
    if(-not $ContinuousReserve){return 'IncompleteConcurrentReserveLoss'}
    if(-not $DestinationManifestExact){return 'IncompleteManifestMismatch'}
    if(-not $PostCopyReserve){return 'IncompletePostCopyReserve'}
    if(-not $AttemptAllocationWithinBudget){return 'IncompleteAttemptBudget'}
    if(-not $RetainedCountWithinCeiling){return 'IncompleteRetainedCount'}
    if(-not $RetainedAllocationWithinCeiling){return 'IncompleteRetainedAllocation'}
    return 'CompleteAndEligibleForNextGate'
}

function Test-DurabilityGate {
    param(
        [bool]$TempContentAndMetadataFlushed=$true,
        [bool]$TempReopenVerified=$true,
        [bool]$NoReplaceRenameSucceeded=$true,
        [bool]$ReviewedAdapter=$true,
        [bool]$DirectoryBarrierDurable=$true,
        [bool]$FinalReopenSucceeded=$true,
        [bool]$FinalIdentityMatches=$true,
        [bool]$FinalBytesHashStateMatch=$true,
        [bool]$FinalBindingsMatch=$true,
        [bool]$PostCopyGatePasses=$true
    )
    if(-not $TempContentAndMetadataFlushed){return 'IncompleteTempFlush'}
    if(-not $TempReopenVerified){return 'IncompleteTempReopen'}
    if(-not $NoReplaceRenameSucceeded){return 'IncompleteRenameOrReplacement'}
    if(-not $ReviewedAdapter){return 'IncompleteUnsupportedAdapter'}
    if(-not $DirectoryBarrierDurable){return 'IncompleteDirectoryPersistence'}
    if(-not $FinalReopenSucceeded){return 'IncompleteFinalReopen'}
    if(-not $FinalIdentityMatches){return 'IncompleteFinalIdentity'}
    if(-not $FinalBytesHashStateMatch){return 'IncompleteFinalContent'}
    if(-not $FinalBindingsMatch){return 'IncompleteFinalBindings'}
    if(-not $PostCopyGatePasses){return 'IncompletePostCopyGate'}
    return 'CompleteAndEligibleForSledOpen'
}

$Adr = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'DECISIONS\0016_strict_parent_relative_height.md')
$Consensus = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md')
$R3Rollout = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md')
$LegacyRollout = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md')
$Index = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\README.md')
$Downgrade = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md')
$Incident = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md')
$Matrix = Get-Content -Raw -LiteralPath (Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md')

# Authority: the revised files pass, but the exact commit still exposes and indexes
# an unlabeled plan that explicitly makes r2 downgrade/incident documents normative.
Add-Check 'IND-R4-AUTH-001' 'authority' 'R3Normative' $(if($Adr -match 'r3 downgrade document is normative' -and $Adr -match 'r3 incident runbook is normative'){'R3Normative'}else{'Missing'})
Add-Check 'IND-R4-AUTH-002' 'authority' 'R2HistoricalOnly' $(if($Adr -match 'r2 downgrade and\s+incident documents are retained only as historical'){'R2HistoricalOnly'}else{'Missing'})
Add-Check 'IND-R4-AUTH-003' 'authority' 'R3Normative' $(if($Consensus -match '\[Downgrade Prevention r3\]' -and $Consensus -match '\[Incident Response Runbook r3\]'){'R3Normative'}else{'Missing'})
Add-Check 'IND-R4-AUTH-004' 'authority' 'R3Normative' $(if($R3Rollout -match 'mechanical downgrade prevention r3' -and $R3Rollout -match 'incident response runbook r3'){'R3Normative'}else{'Missing'})
$LegacyClaimsR2 = $LegacyRollout -match 'governed by three normative documents' -and $LegacyRollout -match 'downgrade prevention r2' -and $LegacyRollout -match 'incident response runbook r2'
$IndexExposesLegacy = $Index -match '\[Strict-height rollout and recovery plan v1\.6\]\(VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN\.md\)'
Add-Check 'IND-R4-AUTH-005' 'authority' 'NoIndexedStaleNormativeR2Plan' $(if($LegacyClaimsR2 -and $IndexExposesLegacy){'IndexedStaleNormativeR2Plan'}else{'NoIndexedStaleNormativeR2Plan'})

# Capacity and allocation attacks.
Add-Check 'IND-R4-CAP-001' 'capacity' 'CompleteAndEligibleForNextGate' (Test-CapacityGate)
Add-Check 'IND-R4-CAP-002' 'capacity' 'RejectUnsignedPolicy' (Test-CapacityGate -SignedPolicy $false)
Add-Check 'IND-R4-CAP-003' 'capacity' 'RejectInvalidAllocationUnit' (Test-CapacityGate -ValidAllocationUnit $false)
Add-Check 'IND-R4-CAP-004' 'capacity' 'RejectUnreviewedOrAmbiguousAllocation' (Test-CapacityGate -ReviewedAllocationAdapter $false)
Add-Check 'IND-R4-CAP-005' 'capacity' 'RejectOverflowOrUnitConversion' (Test-CapacityGate -CheckedArithmetic $false)
Add-Check 'IND-R4-CAP-006' 'capacity' 'RejectUnboundedSparseCompressionOrFilesystem' (Test-CapacityGate -SupportedFileStates $false)
Add-Check 'IND-R4-CAP-007' 'capacity' 'IncompleteSourceChanged' (Test-CapacityGate -SourceStable $false)
Add-Check 'IND-R4-CAP-008' 'capacity' 'IncompleteMetadataBudgetExceeded' (Test-CapacityGate -MetadataWithinBudget $false)
Add-Check 'IND-R4-CAP-009' 'capacity' 'IncompleteFilesystemBudgetExceeded' (Test-CapacityGate -FilesystemOverheadWithinBudget $false)
Add-Check 'IND-R4-CAP-010' 'capacity' 'IncompleteConcurrentReserveLoss' (Test-CapacityGate -ContinuousReserve $false)
Add-Check 'IND-R4-CAP-011' 'capacity' 'IncompleteManifestMismatch' (Test-CapacityGate -DestinationManifestExact $false)
Add-Check 'IND-R4-CAP-012' 'capacity' 'IncompletePostCopyReserve' (Test-CapacityGate -PostCopyReserve $false)
Add-Check 'IND-R4-CAP-013' 'capacity' 'IncompleteAttemptBudget' (Test-CapacityGate -AttemptAllocationWithinBudget $false)
Add-Check 'IND-R4-CAP-014' 'capacity' 'IncompleteRetainedCount' (Test-CapacityGate -RetainedCountWithinCeiling $false)
Add-Check 'IND-R4-CAP-015' 'capacity' 'IncompleteRetainedAllocation' (Test-CapacityGate -RetainedAllocationWithinCeiling $false)
Add-Check 'IND-R4-CAP-016' 'capacity-doc' 'Present' $(if($Downgrade -match 'round_up\(file_size, filesystem_allocation_unit_bytes\)' -and $Downgrade -match 'Integer addition, multiplication, rounding, and\s+unit conversion are checked'){'Present'}else{'Absent'})
Add-Check 'IND-R4-CAP-017' 'capacity-doc' 'Present' $(if($Downgrade -match 'actual_post_copy_free_bytes >= minimum_reserve_bytes_after_copy' -and $Downgrade -match 'actual_retained_allocated_bytes <= maximum_retained_allocated_bytes'){'Present'}else{'Absent'})
Add-Check 'IND-R4-CAP-018' 'capacity-doc' 'FailClosed' $(if($Downgrade -match 'overflow or an unavailable/ambiguous allocation\s+measurement fails closed'){'FailClosed'}else{'Missing'})

# Rename/directory persistence and crash-point attacks.
Add-Check 'IND-R4-DUR-001' 'durability' 'CompleteAndEligibleForSledOpen' (Test-DurabilityGate)
Add-Check 'IND-R4-DUR-002' 'durability' 'IncompleteTempFlush' (Test-DurabilityGate -TempContentAndMetadataFlushed $false)
Add-Check 'IND-R4-DUR-003' 'durability' 'IncompleteTempReopen' (Test-DurabilityGate -TempReopenVerified $false)
Add-Check 'IND-R4-DUR-004' 'durability' 'IncompleteRenameOrReplacement' (Test-DurabilityGate -NoReplaceRenameSucceeded $false)
Add-Check 'IND-R4-DUR-005' 'durability' 'IncompleteUnsupportedAdapter' (Test-DurabilityGate -ReviewedAdapter $false)
Add-Check 'IND-R4-DUR-006' 'durability' 'IncompleteDirectoryPersistence' (Test-DurabilityGate -DirectoryBarrierDurable $false)
Add-Check 'IND-R4-DUR-007' 'durability' 'IncompleteFinalReopen' (Test-DurabilityGate -FinalReopenSucceeded $false)
Add-Check 'IND-R4-DUR-008' 'durability' 'IncompleteFinalIdentity' (Test-DurabilityGate -FinalIdentityMatches $false)
Add-Check 'IND-R4-DUR-009' 'durability' 'IncompleteFinalContent' (Test-DurabilityGate -FinalBytesHashStateMatch $false)
Add-Check 'IND-R4-DUR-010' 'durability' 'IncompleteFinalBindings' (Test-DurabilityGate -FinalBindingsMatch $false)
Add-Check 'IND-R4-DUR-011' 'durability' 'IncompletePostCopyGate' (Test-DurabilityGate -PostCopyGatePasses $false)
Add-Check 'IND-R4-DUR-012' 'durability-doc' 'Present' $(if($Downgrade -match 'no-replace atomic rename' -and $Downgrade -match 'containing directory' -and $Downgrade -match 'adapter must report durable success'){'Present'}else{'Absent'})
Add-Check 'IND-R4-DUR-013' 'durability-doc' 'Present' $(if($Downgrade -match 'reopens the final marker through the same pinned parent handle' -and $Downgrade -match 'expected file identity, canonical bytes, SHA-256, attempt state'){'Present'}else{'Absent'})
Add-Check 'IND-R4-DUR-014' 'durability-doc' 'FailClosed' $(if($Downgrade -match 'final marker is necessary but never sufficient by filename alone' -and $Downgrade -match 'classifies the attempt as `INCOMPLETE`'){'FailClosed'}else{'Missing'})

# Preserved controls and boundaries.
Add-Check 'IND-R4-BND-001' 'boundary' 'Protocol5' $(if($R3Rollout -match 'protocol `5`'){'Protocol5'}else{'Missing'})
Add-Check 'IND-R4-BND-002' 'boundary' 'Consensus4' $(if($R3Rollout -match 'consensus diagnostic version `4`'){'Consensus4'}else{'Missing'})
Add-Check 'IND-R4-BND-003' 'boundary' 'Schema2' $(if($R3Rollout -match 'schema-2'){'Schema2'}else{'Missing'})
Add-Check 'IND-R4-BND-004' 'boundary' 'NoLegacyImport' $(if($R3Rollout -match 'legacy testnet import is out\s+of scope'){'NoLegacyImport'}else{'Missing'})
Add-Check 'IND-R4-BND-005' 'boundary' 'NoCheckpoint' $(if($Consensus -match 'adds no finality checkpoint'){'NoCheckpoint'}else{'Missing'})
Add-Check 'IND-R4-BND-006' 'boundary' 'CumulativeWork' $(if($Adr -match 'Cumulative work remains the fork-choice metric'){'CumulativeWork'}else{'Missing'})
Add-Check 'IND-R4-BND-007' 'boundary' 'Down001Through012' $(if($R3Rollout -match 'downgrade matrix `DOWN-001` through `DOWN-012` must pass'){'Down001Through012'}else{'Missing'})
Add-Check 'IND-R4-BND-008' 'boundary' 'DownstreamNoGo' $(if($R3Rollout -match 'Runtime implementation: \*\*NO-GO\*\*' -and $R3Rollout -match 'VIS timelocks and\s+Vision Exchange value movement remain \*\*NO-GO\*\*'){'DownstreamNoGo'}else{'Missing'})
Add-Check 'IND-R4-BND-009' 'boundary' 'RequiredVectors' $(if($Matrix -match 'DOWN-011' -and $Matrix -match 'DOWN-012'){'RequiredVectors'}else{'Missing'})

$Results | Format-Table -AutoSize
$PassCount = @($Results | Where-Object Status -eq 'PASS').Count
$FailCount = @($Results | Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$PassCount fail=$FailCount total=$($Results.Count)"
if($FailCount -gt 0){exit 1}
