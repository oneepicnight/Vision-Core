# Vision-Core v1.6 independent strict-height model
#
# Non-production review tooling. This script intentionally does not import or
# call Vision-Core. It models only genesis identity, ordered hash ancestry, and
# checked parent-relative u64 height.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$MaxHeight = [uint64]::MaxValue

function Test-HeightPair {
    param(
        [uint64]$ParentNumber,
        [uint64]$ChildNumber,
        [bool]$IsGenesis
    )

    if ($IsGenesis) {
        if ($ChildNumber -eq 0) { return 'Accept' }
        return 'GenesisViolation'
    }
    if ($ParentNumber -eq $MaxHeight) { return 'ParentHeightOverflow' }
    $Expected = [uint64]($ParentNumber + 1)
    if ($ChildNumber -ne $Expected) { return 'ParentRelativeHeightMismatch' }
    return 'Accept'
}

function Test-OrderedBranch {
    param([object[]]$Headers)

    if ($Headers.Count -eq 0) {
        return [pscustomobject]@{ Result = 'BrokenAncestry'; Index = 0; Block = '<empty>' }
    }

    $Genesis = $Headers[0]
    if (-not $Genesis.IsGenesis -or $Genesis.Number -ne 0 -or $null -ne $Genesis.ParentId) {
        return [pscustomobject]@{ Result = 'GenesisViolation'; Index = 0; Block = $Genesis.Id }
    }

    for ($Index = 1; $Index -lt $Headers.Count; $Index++) {
        $Parent = $Headers[$Index - 1]
        $Child = $Headers[$Index]
        if ($Child.IsGenesis) {
            return [pscustomobject]@{ Result = 'GenesisViolation'; Index = $Index; Block = $Child.Id }
        }
        if ($Child.ParentId -ne $Parent.Id) {
            return [pscustomobject]@{ Result = 'BrokenAncestry'; Index = $Index; Block = $Child.Id }
        }
        $Result = Test-HeightPair -ParentNumber $Parent.Number -ChildNumber $Child.Number -IsGenesis $false
        if ($Result -ne 'Accept') {
            return [pscustomobject]@{ Result = $Result; Index = $Index; Block = $Child.Id }
        }
    }

    return [pscustomobject]@{ Result = 'Accept'; Index = $null; Block = $null }
}

$PairVectors = @(
    @{ Id = 'HGT-001'; Parent = [uint64]0; Child = [uint64]1; Genesis = $false; Expected = 'Accept' },
    @{ Id = 'HGT-002'; Parent = [uint64]0; Child = [uint64]0; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-003'; Parent = [uint64]0; Child = [uint64]2; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-004'; Parent = [uint64]0; Child = [uint64]100; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-005'; Parent = [uint64]0; Child = $MaxHeight; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-006'; Parent = [uint64]100; Child = [uint64]101; Genesis = $false; Expected = 'Accept' },
    @{ Id = 'HGT-007'; Parent = [uint64]100; Child = [uint64]100; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-008'; Parent = [uint64]100; Child = [uint64]102; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-009'; Parent = [uint64]100; Child = [uint64]1; Genesis = $false; Expected = 'ParentRelativeHeightMismatch' },
    @{ Id = 'HGT-010'; Parent = $MaxHeight; Child = [uint64]0; Genesis = $false; Expected = 'ParentHeightOverflow' },
    @{ Id = 'GEN-001'; Parent = [uint64]0; Child = [uint64]0; Genesis = $true; Expected = 'Accept' },
    @{ Id = 'GEN-002'; Parent = [uint64]0; Child = [uint64]1; Genesis = $true; Expected = 'GenesisViolation' }
)

foreach ($Vector in $PairVectors) {
    $Actual = Test-HeightPair -ParentNumber $Vector.Parent -ChildNumber $Vector.Child -IsGenesis $Vector.Genesis
    if ($Actual -ne $Vector.Expected) { throw "$($Vector.Id): expected $($Vector.Expected), got $Actual" }
    [pscustomobject]@{ Vector = $Vector.Id; Expected = $Vector.Expected; Actual = $Actual; Status = 'PASS' }
}

$ValidBranch = @(
    [pscustomobject]@{ Id = 'G'; ParentId = $null; Number = [uint64]0; IsGenesis = $true },
    [pscustomobject]@{ Id = 'A'; ParentId = 'G'; Number = [uint64]1; IsGenesis = $false },
    [pscustomobject]@{ Id = 'B'; ParentId = 'A'; Number = [uint64]2; IsGenesis = $false }
)
$MismatchBranch = @(
    $ValidBranch[0],
    $ValidBranch[1],
    [pscustomobject]@{ Id = 'C'; ParentId = 'A'; Number = [uint64]3; IsGenesis = $false }
)
$BrokenBranch = @(
    $ValidBranch[0],
    [pscustomobject]@{ Id = 'D'; ParentId = 'not-G'; Number = [uint64]1; IsGenesis = $false }
)

$BranchVectors = @(
    @{ Id = 'BR-VALID-HIGHER-WORK'; Headers = $ValidBranch; Expected = 'Accept'; First = $null },
    @{ Id = 'BR-MALFORMED-GREATER-WORK'; Headers = $MismatchBranch; Expected = 'ParentRelativeHeightMismatch'; First = 'C' },
    @{ Id = 'BR-BROKEN-ANCESTRY'; Headers = $BrokenBranch; Expected = 'BrokenAncestry'; First = 'D' }
)

foreach ($Vector in $BranchVectors) {
    $Actual = Test-OrderedBranch -Headers $Vector.Headers
    if ($Actual.Result -ne $Vector.Expected -or $Actual.Block -ne $Vector.First) {
        throw "$($Vector.Id): expected $($Vector.Expected) at $($Vector.First), got $($Actual.Result) at $($Actual.Block)"
    }
    [pscustomobject]@{ Vector = $Vector.Id; Expected = $Vector.Expected; Actual = $Actual.Result; FirstInvalid = $Actual.Block; Status = 'PASS' }
}
