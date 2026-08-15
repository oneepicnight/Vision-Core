# Vision-Core v1.6-r1 independent design model
#
# Non-production review tooling. This script imports no Vision-Core code and
# opens no database. It models the corrected terminal-height rule, active-store
# admission, supported legacy path behavior, and the documented incident-state
# transitions.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$MaxBlockHeight = [uint64]269107199
$U64Max = [uint64]::MaxValue
$Results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param(
        [string]$Vector,
        [string]$Expected,
        [string]$Actual,
        [string]$Area
    )

    $Results.Add([pscustomobject]@{
        Vector = $Vector
        Area = $Area
        Expected = $Expected
        Actual = $Actual
        Status = if ($Expected -eq $Actual) { 'PASS' } else { 'FAIL' }
    })
}

function Test-StrictChild {
    param(
        [uint64]$ParentNumber,
        [uint64]$ChildNumber
    )

    if ($ParentNumber -eq $MaxBlockHeight) {
        return 'TerminalHeightReached'
    }
    if ($ParentNumber -gt $MaxBlockHeight) {
        if ($ParentNumber -eq $U64Max) { return 'InvalidParentHeightOverflow' }
        return 'InvalidParentAboveMaximum'
    }
    if ($ChildNumber -gt $MaxBlockHeight) {
        return 'HeightLimitExceeded'
    }

    $Expected = [uint64]($ParentNumber + 1)
    if ($ChildNumber -ne $Expected) {
        return 'InvalidParentRelativeHeight'
    }
    return 'Accept'
}

function Test-OrderedBranch {
    param([object[]]$Headers)

    if ($Headers.Count -eq 0) { return 'BrokenAncestry' }
    if (-not $Headers[0].IsGenesis -or $Headers[0].Number -ne 0 -or $null -ne $Headers[0].ParentId) {
        return 'GenesisViolation'
    }

    for ($Index = 1; $Index -lt $Headers.Count; $Index++) {
        $Parent = $Headers[$Index - 1]
        $Child = $Headers[$Index]
        if ($Child.ParentId -ne $Parent.Id) { return 'BrokenAncestry' }
        $Result = Test-StrictChild -ParentNumber $Parent.Number -ChildNumber $Child.Number
        if ($Result -ne 'Accept') { return $Result }
    }
    return 'Accept'
}

function Test-ActiveAdmission {
    param(
        [string]$StoreState,
        [int]$ValidSignatures,
        [bool]$SameFilesystem,
        [bool]$AtomicPointer,
        [bool]$IdentityMatch,
        [bool]$ImmutableControlsMatch,
        [bool]$SemanticReplayPass
    )

    if ($StoreState -ne 'COMPLETE') { return 'RejectIncompleteStore' }
    if ($ValidSignatures -ne 2) { return 'RejectSignatureThreshold' }
    if (-not $SameFilesystem) { return 'RejectCrossFilesystem' }
    if (-not $AtomicPointer) { return 'RejectNonAtomicPointer' }
    if (-not $IdentityMatch) { return 'RejectIdentityMismatch' }
    if (-not $ImmutableControlsMatch) { return 'RejectControlTamper' }
    if (-not $SemanticReplayPass) { return 'RejectSemanticReplay' }
    return 'Admit'
}

function Get-LegacyDatabasePath {
    param([string]$ConfiguredDataDirectory)
    return [IO.Path]::GetFullPath((Join-Path $ConfiguredDataDirectory 'chain.db'))
}

function Test-StrictStartupConfig {
    param(
        [bool]$HasLegacyVariable,
        [bool]$HasStrictVariable,
        [bool]$HasLegacyResidue,
        [bool]$IdentityMatch
    )

    if ($HasLegacyVariable -and $HasStrictVariable) { return 'RejectAmbiguousConfig' }
    if (-not $HasStrictVariable) { return 'RejectMissingStrictRoot' }
    if ($HasLegacyVariable) { return 'RejectLegacyConfig' }
    if ($HasLegacyResidue) { return 'DowngradeResidueDetected' }
    if (-not $IdentityMatch) { return 'RejectIdentityMismatch' }
    return 'Admit'
}

function Test-Directive {
    param(
        [string]$Key,
        [string]$ExpectedKey,
        [int]$Sequence,
        [int]$ExpectedSequence,
        [bool]$NotExpired,
        [bool]$PriorHashMatch,
        [bool]$LaunchMatch
    )

    if ($Key -ne $ExpectedKey) { return 'RejectWrongKey' }
    if (-not $LaunchMatch) { return 'RejectWrongLaunch' }
    if (-not $NotExpired) { return 'RejectExpired' }
    if ($Sequence -ne $ExpectedSequence) { return 'RejectSequence' }
    if (-not $PriorHashMatch) { return 'RejectPriorHash' }
    return 'AcceptDirective'
}

function Test-IncidentTransition {
    param(
        [string]$From,
        [string]$To
    )

    # Exact transitions printed under "Only these transitions are allowed" in
    # the r1 incident runbook.
    $Allowed = @{
        'DESIGN' = @('STAGED')
        'STAGED' = @('PARTIAL_LAUNCH')
        'PARTIAL_LAUNCH' = @('ACTIVE')
        'ACTIVE' = @('HALT_DECLARED')
        'HALT_DECLARED' = @('EVIDENCE_FROZEN')
        'EVIDENCE_FROZEN' = @('RECOVERY_CANDIDATE', 'RESET_OR_NEW_NETWORK_PENDING')
        'RECOVERY_CANDIDATE' = @('REQUALIFYING')
        'REQUALIFYING' = @('RESUME_AUTHORIZED')
        'RESUME_AUTHORIZED' = @('ACTIVE')
    }

    if ($Allowed.ContainsKey($From) -and $Allowed[$From] -contains $To) {
        return 'Allowed'
    }
    return 'Denied'
}

$HeightVectors = @(
    @{ Id = 'R1-HGT-001'; Parent = [uint64]0; Child = [uint64]1; Expected = 'Accept' },
    @{ Id = 'R1-HGT-002'; Parent = [uint64]0; Child = [uint64]2; Expected = 'InvalidParentRelativeHeight' },
    @{ Id = 'R1-HGT-003'; Parent = [uint64]100; Child = [uint64]101; Expected = 'Accept' },
    @{ Id = 'R1-HGT-004'; Parent = [uint64]100; Child = [uint64]102; Expected = 'InvalidParentRelativeHeight' },
    @{ Id = 'R1-HGT-005'; Parent = $MaxBlockHeight - 1; Child = $MaxBlockHeight; Expected = 'Accept' },
    @{ Id = 'R1-HGT-006'; Parent = $MaxBlockHeight; Child = [uint64]0; Expected = 'TerminalHeightReached' },
    @{ Id = 'R1-HGT-007'; Parent = $MaxBlockHeight; Child = $MaxBlockHeight; Expected = 'TerminalHeightReached' },
    @{ Id = 'R1-HGT-008'; Parent = $MaxBlockHeight; Child = $MaxBlockHeight + 1; Expected = 'TerminalHeightReached' },
    @{ Id = 'R1-HGT-009'; Parent = $MaxBlockHeight - 1; Child = $MaxBlockHeight + 1; Expected = 'HeightLimitExceeded' },
    @{ Id = 'R1-HGT-010'; Parent = $U64Max; Child = [uint64]0; Expected = 'InvalidParentHeightOverflow' }
)
foreach ($Vector in $HeightVectors) {
    $Actual = Test-StrictChild -ParentNumber $Vector.Parent -ChildNumber $Vector.Child
    Add-Result -Vector $Vector.Id -Area 'height' -Expected $Vector.Expected -Actual $Actual
}

$Genesis = [pscustomobject]@{ Id = 'G'; ParentId = $null; Number = [uint64]0; IsGenesis = $true }
$ValidA = [pscustomobject]@{ Id = 'A'; ParentId = 'G'; Number = [uint64]1; IsGenesis = $false }
$ValidB = [pscustomobject]@{ Id = 'B'; ParentId = 'A'; Number = [uint64]2; IsGenesis = $false }
$BadB = [pscustomobject]@{ Id = 'C'; ParentId = 'A'; Number = [uint64]3; IsGenesis = $false }
Add-Result -Vector 'R1-BR-001' -Area 'branch' -Expected 'Accept' -Actual (Test-OrderedBranch @($Genesis, $ValidA, $ValidB))
Add-Result -Vector 'R1-BR-002' -Area 'branch' -Expected 'InvalidParentRelativeHeight' -Actual (Test-OrderedBranch @($Genesis, $ValidA, $BadB))

$AdmitArgs = @{
    StoreState = 'COMPLETE'; ValidSignatures = 2; SameFilesystem = $true
    AtomicPointer = $true; IdentityMatch = $true; ImmutableControlsMatch = $true
    SemanticReplayPass = $true
}
Add-Result -Vector 'R1-MIG-001' -Area 'migration' -Expected 'Admit' -Actual (Test-ActiveAdmission @AdmitArgs)
$BuildingArgs = $AdmitArgs.Clone(); $BuildingArgs.StoreState = 'BUILDING'
Add-Result -Vector 'R1-MIG-002' -Area 'migration' -Expected 'RejectIncompleteStore' -Actual (Test-ActiveAdmission @BuildingArgs)
$UnsignedArgs = $AdmitArgs.Clone(); $UnsignedArgs.ValidSignatures = 1
Add-Result -Vector 'R1-MIG-003' -Area 'migration' -Expected 'RejectSignatureThreshold' -Actual (Test-ActiveAdmission @UnsignedArgs)
$CrossFsArgs = $AdmitArgs.Clone(); $CrossFsArgs.SameFilesystem = $false
Add-Result -Vector 'R1-MIG-004' -Area 'migration' -Expected 'RejectCrossFilesystem' -Actual (Test-ActiveAdmission @CrossFsArgs)
$TamperedArgs = $AdmitArgs.Clone(); $TamperedArgs.ImmutableControlsMatch = $false
Add-Result -Vector 'R1-MIG-005' -Area 'migration' -Expected 'RejectControlTamper' -Actual (Test-ActiveAdmission @TamperedArgs)
$ReplayArgs = $AdmitArgs.Clone(); $ReplayArgs.SemanticReplayPass = $false
Add-Result -Vector 'R1-MIG-006' -Area 'migration' -Expected 'RejectSemanticReplay' -Actual (Test-ActiveAdmission @ReplayArgs)

$SyntheticRoot = Join-Path ([IO.Path]::GetTempPath()) 'vision-r1-model-strict-root'
$StrictStore = [IO.Path]::GetFullPath((Join-Path $SyntheticRoot 'stores\store-1\store-v2.sled'))
$LegacyAtRoot = Get-LegacyDatabasePath $SyntheticRoot
$LegacyAtStore = Get-LegacyDatabasePath $StrictStore
Add-Result -Vector 'R1-DOWN-001' -Area 'downgrade' -Expected 'Isolated' -Actual $(if ($LegacyAtRoot -ne $StrictStore) { 'Isolated' } else { 'Collision' })
Add-Result -Vector 'R1-DOWN-002' -Area 'downgrade' -Expected 'Isolated' -Actual $(if ($LegacyAtStore -ne $StrictStore) { 'Isolated' } else { 'Collision' })
Add-Result -Vector 'R1-DOWN-003' -Area 'downgrade' -Expected 'RejectMissingStrictRoot' -Actual (Test-StrictStartupConfig $true $false $false $true)
Add-Result -Vector 'R1-DOWN-004' -Area 'downgrade' -Expected 'RejectAmbiguousConfig' -Actual (Test-StrictStartupConfig $true $true $false $true)
Add-Result -Vector 'R1-DOWN-005' -Area 'downgrade' -Expected 'DowngradeResidueDetected' -Actual (Test-StrictStartupConfig $false $true $true $true)

Add-Result -Vector 'R1-INC-001' -Area 'directive' -Expected 'AcceptDirective' -Actual (Test-Directive 'IC-A' 'IC-A' 4 4 $true $true $true)
Add-Result -Vector 'R1-INC-002' -Area 'directive' -Expected 'RejectWrongKey' -Actual (Test-Directive 'IC-B' 'IC-A' 4 4 $true $true $true)
Add-Result -Vector 'R1-INC-003' -Area 'directive' -Expected 'RejectExpired' -Actual (Test-Directive 'IC-A' 'IC-A' 4 4 $false $true $true)
Add-Result -Vector 'R1-INC-004' -Area 'directive' -Expected 'RejectSequence' -Actual (Test-Directive 'IC-A' 'IC-A' 3 4 $true $true $true)
Add-Result -Vector 'R1-INC-005' -Area 'directive' -Expected 'RejectPriorHash' -Actual (Test-Directive 'IC-A' 'IC-A' 4 4 $true $false $true)
Add-Result -Vector 'R1-INC-006' -Area 'state' -Expected 'Allowed' -Actual (Test-IncidentTransition 'ACTIVE' 'HALT_DECLARED')
Add-Result -Vector 'R1-INC-007' -Area 'state' -Expected 'Allowed' -Actual (Test-IncidentTransition 'PARTIAL_LAUNCH' 'HALT_DECLARED')
Add-Result -Vector 'R1-INC-008' -Area 'state' -Expected 'Denied' -Actual (Test-IncidentTransition 'RESUME_AUTHORIZED' 'PARTIAL_LAUNCH')

$Results | Format-Table -AutoSize
$PassCount = @($Results | Where-Object Status -eq 'PASS').Count
$FailCount = @($Results | Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$PassCount fail=$FailCount total=$($Results.Count)"

if ($FailCount -gt 0) { exit 1 }
