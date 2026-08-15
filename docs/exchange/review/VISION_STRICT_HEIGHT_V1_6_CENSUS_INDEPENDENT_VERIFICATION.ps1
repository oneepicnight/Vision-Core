# Vision-Core strict-height v1.6 census independent verification
#
# Read-only review tooling. This script parses frozen evidence files and Git
# metadata. It does not start Vision software, open a database engine, inspect
# database keys, contact a peer, or write into the reviewed repository.

param(
    [Parameter(Mandatory = $true)]
    [string]$RepositoryRoot,

    [string]$ProvenancePath =
        'C:\Users\bighe\vision-internet-soak\seed-public-dryrun-20260803T130614Z\provenance.txt'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$expectedCommit = 'acb6195bddf8703fb9c02fb225d894f77b7d09cc'
$expectedTree = '329502d9e4797e0c98aa871980361336453faa05'
$runtimeBaseline = '890c98a02c7147e166805fe52002d22d1fcd81f9'
$designCommit = '06445a841f8273e48c7921f8a7ba0f146c6c80b4'
$expectedPayloadHash = 'e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549'
$expectedDraftHash = '86d970422a6f75dda61b1225e94cf696f1c26f65eb3e56c4367749626e553f5e'

$script:passCount = 0
$script:failCount = 0

function Test-Assertion {
    param(
        [bool]$Condition,
        [string]$Name,
        [string]$Detail
    )

    if ($Condition) {
        $script:passCount++
        Write-Output "PASS | $Name | $Detail"
    } else {
        $script:failCount++
        Write-Output "FAIL | $Name | $Detail"
    }
}

function Get-Sha256 {
    param([string]$Path)
    return (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

function Test-KeyOrder {
    param(
        [object]$Value,
        [string]$JsonPath,
        [System.Collections.Generic.List[string]]$Errors
    )

    if ($null -eq $Value) {
        return
    }

    if ($Value -is [System.Management.Automation.PSCustomObject]) {
        $names = @($Value.PSObject.Properties.Name)
        $sorted = @($names | Sort-Object)
        if (($names -join [char]0) -cne ($sorted -join [char]0)) {
            $Errors.Add("$JsonPath object keys are not lexicographically sorted")
        }
        foreach ($property in $Value.PSObject.Properties) {
            Test-KeyOrder -Value $property.Value `
                -JsonPath "$JsonPath.$($property.Name)" -Errors $Errors
        }
        return
    }

    if ($Value -is [System.Collections.IEnumerable] -and
        $Value -isnot [string]) {
        $index = 0
        foreach ($item in $Value) {
            Test-KeyOrder -Value $item -JsonPath "$JsonPath[$index]" `
                -Errors $Errors
            $index++
        }
    }
}

function Get-OutsideStringWhitespacePositions {
    param([string]$Text)

    $insideString = $false
    $escaped = $false
    $positions = [System.Collections.Generic.List[int]]::new()

    for ($index = 0; $index -lt $Text.Length; $index++) {
        $character = $Text[$index]
        if ($insideString) {
            if ($escaped) {
                $escaped = $false
            } elseif ($character -eq [char]92) {
                $escaped = $true
            } elseif ($character -eq [char]34) {
                $insideString = $false
            }
        } else {
            if ($character -eq [char]34) {
                $insideString = $true
            } elseif ([char]::IsWhiteSpace($character)) {
                $positions.Add($index)
            }
        }
    }

    return $positions
}

function Test-CanonicalJson {
    param([string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $utf8Valid = $true
    try {
        $text = [System.Text.UTF8Encoding]::new($false, $true).GetString($bytes)
    } catch {
        $utf8Valid = $false
        $text = ''
    }

    $parseValid = $true
    try {
        $parsed = $text | ConvertFrom-Json
    } catch {
        $parseValid = $false
        $parsed = $null
    }

    $keyErrors = [System.Collections.Generic.List[string]]::new()
    if ($parseValid) {
        Test-KeyOrder -Value $parsed -JsonPath '$' -Errors $keyErrors
    }

    $whitespace = @(Get-OutsideStringWhitespacePositions -Text $text)
    $onlyFinalLf = $whitespace.Count -eq 1 -and
        $whitespace[0] -eq ($text.Length - 1) -and
        $text[$whitespace[0]] -eq [char]10
    $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xef -and
        $bytes[1] -eq 0xbb -and $bytes[2] -eq 0xbf

    return [pscustomobject]@{
        HasBom = $hasBom
        JsonParseValid = $parseValid
        KeyOrderValid = $keyErrors.Count -eq 0
        OnlyFinalLfWhitespace = $onlyFinalLf
        TrailingLf = $bytes.Length -gt 0 -and $bytes[-1] -eq 0x0a
        TrailingCrLf = $bytes.Length -gt 1 -and $bytes[-2] -eq 0x0d -and
            $bytes[-1] -eq 0x0a
        Utf8Valid = $utf8Valid
    }
}

function Get-GroupCount {
    param(
        [object[]]$Rows,
        [string]$Property,
        [string]$Value
    )
    return @($Rows | Where-Object { $_.$Property -ceq $Value }).Count
}

$root = [System.IO.Path]::GetFullPath($RepositoryRoot)
$evidence = Join-Path $root 'docs\exchange\evidence\strict-height-census-v1'

Push-Location $root
try {
    $head = (& git rev-parse HEAD).Trim()
    $tree = (& git rev-parse 'HEAD^{tree}').Trim()
    Test-Assertion ($LASTEXITCODE -eq 0 -and $head -ceq $expectedCommit) `
        'candidate commit' "$head"
    Test-Assertion ($tree -ceq $expectedTree) 'candidate tree' "$tree"

    $runtimeDelta = @(& git diff --name-only "$runtimeBaseline..HEAD" -- `
        src Cargo.toml Cargo.lock)
    Test-Assertion ($LASTEXITCODE -eq 0 -and $runtimeDelta.Count -eq 0) `
        'runtime and Cargo delta' 'none'

    $expectedHashes = [ordered]@{
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_CHAIN_DATABASES.csv' =
            'e3006db3a1fd8a1e2208ae01296470a563394b5ceb456a9149dfa222e0a1433d'
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_STRICT_STORES.csv' =
            'f1945cd6c19e56b3c1c78943ef5ec18116907a4ca1efc40a57d48ab1db7adfc5'
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_LEGACY_DATABASES.csv' =
            '035f48cbbd300a8c0053ccd4f7e3a8f667e74137de0633ded5681bb03c684da3'
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_BINARIES.csv' =
            '316c6e6caa4fef1bace1064859536de8ec9282e96112cbe161e0496105f83223'
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_SUMMARY.json' =
            '7300be1f263d68996788fafb2926f08f01f205442c4b7c7c2a87cbb3d15a1929'
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_OUTPUT_SHA256.csv' =
            '945ce67221da3f3dbd6765c317588b5a6a99e95313bd812d9811ac9f39b4a4ba'
        'VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_CORE_DATABASES.csv' =
            '1c2e133cfe5d7c35632da95150e850618702acacf7276c7e6c112881e20fd3bc'
        'VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_LEGACY_DATABASES.csv' =
            '0301ba3cd02dd729e3a806ac7dc1a77a47d1b2b01d0d0be6628639783c38c8a6'
        'VISION_NODE_GITHUB_REFS_20260815.txt' =
            '43512506fda2bc975df207408fa3615660392f8c110a96baadd16fe85fb6a866'
        'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json' =
            $expectedPayloadHash
        'VISION_STRICT_HEIGHT_V1_6_CENSUS_UNSIGNED_DRAFT.json' =
            $expectedDraftHash
    }

    foreach ($entry in $expectedHashes.GetEnumerator()) {
        $path = Join-Path $evidence $entry.Key
        $actual = Get-Sha256 -Path $path
        Test-Assertion ($actual -ceq $entry.Value) "SHA-256 $($entry.Key)" $actual
    }

    $hashManifest = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_OUTPUT_SHA256.csv'))
    $manifestMatches = 0
    foreach ($row in $hashManifest) {
        $path = Join-Path $evidence $row.file
        $actualHash = Get-Sha256 -Path $path
        $actualSize = (Get-Item -LiteralPath $path).Length
        if ($actualHash -ceq $row.sha256 -and
            $actualSize -eq [int64]$row.size_bytes) {
            $manifestMatches++
        }
    }
    Test-Assertion ($hashManifest.Count -eq 5 -and $manifestMatches -eq 5) `
        'local output hash manifest' "$manifestMatches/5 hash and size rows"

    $localCore = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_CHAIN_DATABASES.csv'))
    $ownerCore = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_CORE_DATABASES.csv'))
    $localLegacy = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_LEGACY_DATABASES.csv'))
    $ownerLegacy = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_LEGACY_DATABASES.csv'))
    $binaries = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_BINARIES.csv'))
    $strictStores = @(Import-Csv -LiteralPath (Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_STRICT_STORES.csv'))

    Test-Assertion ($ownerCore.Count -eq 4110) 'owner-classified Core rows' `
        "$($ownerCore.Count)"
    Test-Assertion ((Get-GroupCount $ownerCore classification `
        'MODERN_CORE_GENESIS_ONLY') -eq 1) 'Core genesis-only classification' '1'
    Test-Assertion ((Get-GroupCount $ownerCore classification `
        'MODERN_CORE_QUALIFICATION_OR_SOAK') -eq 4109) `
        'Core qualification classification' '4109'
    Test-Assertion ($ownerLegacy.Count -eq 45) 'owner-classified legacy rows' `
        "$($ownerLegacy.Count)"
    Test-Assertion ((Get-GroupCount $ownerLegacy classification `
        'OLD_VISION_NODE_TESTNET') -eq 40) 'legacy Vision Node classification' '40'
    Test-Assertion ((Get-GroupCount $ownerLegacy classification `
        'CONSTELLATION_SYNTHETIC_TESTNET') -eq 5) `
        'Constellation classification' '5'
    Test-Assertion ($binaries.Count -eq 248) 'binary rows' "$($binaries.Count)"
    Test-Assertion ($strictStores.Count -eq 0) 'strict-store rows' '0'

    $allOwnerRows = @($ownerCore) + @($ownerLegacy)
    $openedRows = @($allOwnerRows | Where-Object {
        $_.opened_by_census.ToLowerInvariant() -ne 'false'
    })
    $valueRows = @($allOwnerRows | Where-Object {
        $_.represented_user_value.ToLowerInvariant() -ne 'false'
    })
    $unknownRows = @($allOwnerRows | Where-Object {
        $_.classification -match 'POSSIBLE_PRODUCTION_HISTORY|UNSUPPORTED_OR_UNKNOWN'
    })
    Test-Assertion ($openedRows.Count -eq 0) 'databases opened by census' '0/4155'
    Test-Assertion ($valueRows.Count -eq 0) 'rows representing user value' '0/4155'
    Test-Assertion ($unknownRows.Count -eq 0) 'blocking owner classifications' '0'

    $coreLocations = @($localCore.location | Sort-Object -Unique)
    $ownerCoreLocations = @($ownerCore.location | Sort-Object -Unique)
    $legacyLocations = @($localLegacy.location | Sort-Object -Unique)
    $ownerLegacyLocations = @($ownerLegacy.location | Sort-Object -Unique)
    Test-Assertion ($coreLocations.Count -eq 4110 -and
        ($coreLocations -join [char]0) -ceq ($ownerCoreLocations -join [char]0)) `
        'Core location bijection' '4110/4110 unique paths preserved'
    Test-Assertion ($legacyLocations.Count -eq 45 -and
        ($legacyLocations -join [char]0) -ceq ($ownerLegacyLocations -join [char]0)) `
        'legacy location bijection' '45/45 unique paths preserved'

    Test-Assertion ((Get-GroupCount $localCore classification `
        'UNSUPPORTED_OR_UNKNOWN') -eq 11) 'provisional Core ambiguities' `
        '11, all owner-resolved'
    Test-Assertion ((Get-GroupCount $localLegacy classification `
        'UNSUPPORTED_OR_UNKNOWN') -eq 39) 'provisional legacy ambiguities' `
        '39, all owner-resolved'

    $summaryPath = Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_SUMMARY.json'
    $summary = Get-Content -LiteralPath $summaryPath -Raw | ConvertFrom-Json
    Test-Assertion ($summary.opened_database_count -eq 0 -and
        $summary.node_process_count -eq 0 -and
        $summary.node_listener_count -eq 0 -and
        $summary.service_count -eq 0 -and
        $summary.scheduled_task_count -eq 0) 'local census inactive state' `
        '0 opens, processes, listeners, services, and tasks'

    $payloadPath = Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json'
    $draftPath = Join-Path $evidence `
        'VISION_STRICT_HEIGHT_V1_6_CENSUS_UNSIGNED_DRAFT.json'
    foreach ($jsonPath in @($payloadPath, $draftPath)) {
        $canonical = Test-CanonicalJson -Path $jsonPath
        $canonicalPass = $canonical.Utf8Valid -and -not $canonical.HasBom -and
            $canonical.JsonParseValid -and $canonical.KeyOrderValid -and
            $canonical.OnlyFinalLfWhitespace -and $canonical.TrailingLf -and
            -not $canonical.TrailingCrLf
        Test-Assertion $canonicalPass "canonical JSON $(Split-Path $jsonPath -Leaf)" `
            'UTF-8, no BOM, sorted keys, compact, terminal LF'
    }

    $payload = Get-Content -LiteralPath $payloadPath -Raw | ConvertFrom-Json
    $draft = Get-Content -LiteralPath $draftPath -Raw | ConvertFrom-Json
    Test-Assertion ($payload.operator_id -ceq 'repository-owner-primary' -and
        $payload.response_type -ceq 'COMPLETE_INVENTORY' -and
        $payload.did_any_item_represent_user_value -eq $false -and
        @($payload.unknown_items).Count -eq 0) 'operator payload semantics' `
        'sole operator, complete inventory, no value, no unknowns'
    Test-Assertion ($draft.design_commit -ceq $designCommit -and
        $draft.source_baseline_commit -ceq $runtimeBaseline -and
        $draft.protocol -eq 5 -and $draft.consensus_diagnostic_version -eq 4 -and
        $draft.ruleset_id -ceq 'vision-mainnet-consensus-v4-strict-height-v1') `
        'draft identity tuple' 'design, baseline, protocol, diagnostic, ruleset match'
    Test-Assertion (@($draft.operators).Count -eq 1 -and
        $draft.operators[0].operator_id -ceq 'repository-owner-primary' -and
        $draft.operators[0].response_payload_sha256 -ceq $expectedPayloadHash) `
        'draft operator binding' 'one operator bound to frozen payload hash'
    Test-Assertion ($draft.repository_owner_key_id -ceq 'PENDING' -and
        $draft.operators[0].signature_status -ceq 'UNSIGNED' -and
        $null -eq $draft.operators[0].signature -and
        @($draft.signatures).Count -eq 0 -and
        $draft.conclusion -ceq 'PENDING_SIGNATURES_AND_INDEPENDENT_REVIEW') `
        'pre-signing state' 'key ID and signatures intentionally pending'
    Test-Assertion (@($draft.unknown_items).Count -eq 0 -and
        @($draft.unreachable_or_nonresponding_people).Count -eq 0) `
        'draft blocking-gap arrays' 'both empty'

    if (Test-Path -LiteralPath $ProvenancePath) {
        $provenanceHash = Get-Sha256 -Path $ProvenancePath
        Test-Assertion ($provenanceHash -ceq
            'e81a2363715c5acb4ff230cbccefd0345027923532fc3cc2411a4808e22062e2') `
            'WAN dry-run provenance SHA-256' $provenanceHash
    } else {
        Test-Assertion $false 'WAN dry-run provenance SHA-256' `
            "missing path: $ProvenancePath"
    }
} finally {
    Pop-Location
}

Write-Output "SUMMARY | PASS=$script:passCount | FAIL=$script:failCount"
if ($script:failCount -ne 0) {
    exit 1
}
