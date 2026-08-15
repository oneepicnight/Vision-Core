# Vision-Core strict-height local census inventory
#
# Non-production, read-only discovery tooling. This script never initializes a
# Vision process, invokes a database engine, or writes beneath a discovered
# database. It reads filesystem metadata and hashes retained artifacts, then
# writes only to the caller-supplied evidence directory.

param(
    [Parameter(Mandatory = $true)]
    [string]$OutputDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$output = [System.IO.Path]::GetFullPath($OutputDirectory)
if (-not (Test-Path -LiteralPath $output)) {
    New-Item -ItemType Directory -Path $output | Out-Null
}
if (-not (Get-Item -LiteralPath $output).PSIsContainer) {
    throw "OutputDirectory is not a directory: $output"
}

$userProfile = [System.IO.Path]::GetFullPath($env:USERPROFILE).TrimEnd('\')
$visionRoot = 'C:\Vision'
$roots = @($visionRoot, $userProfile)

function Convert-ToLogicalPath {
    param([string]$Path)
    $full = [System.IO.Path]::GetFullPath($Path)
    if ($full.StartsWith($userProfile, [System.StringComparison]::OrdinalIgnoreCase)) {
        return '$USER_PROFILE' + $full.Substring($userProfile.Length)
    }
    return $full
}

function Get-ProvisionalCoreClassification {
    param([string]$Path)
    $logical = Convert-ToLogicalPath $Path
    if ($logical -eq 'C:\Vision\vision-core\vision-core\data\chain.db') {
        return 'MODERN_CORE_GENESIS_ONLY'
    }
    if ($logical -match '^C:\\Vision\\Evidence\\' -or
        $logical -match '^\$USER_PROFILE\\AppData\\Local\\Temp\\' -or
        $logical -match '(?i)(test|temp|tmp|target|diagnostic|diag|qualification|validation|soak|replay|rerun|smoke|focused|settlement|three[_-]miner|short[_-]sync|evidence|codex)') {
        return 'MODERN_CORE_QUALIFICATION_OR_SOAK'
    }
    return 'UNSUPPORTED_OR_UNKNOWN'
}

$chainDirectories = [System.Collections.Generic.List[object]]::new()
foreach ($root in $roots) {
    Get-ChildItem -LiteralPath $root -Directory -Recurse -Force -Filter 'chain.db' `
        -ErrorAction SilentlyContinue | ForEach-Object {
            $files = @(Get-ChildItem -LiteralPath $_.FullName -File -Force -ErrorAction SilentlyContinue)
            $topLevelBytes = if ($files.Count) {
                [uint64](($files | Measure-Object Length -Sum).Sum)
            } else {
                [uint64]0
            }
            $chainDirectories.Add([pscustomobject]@{
                artifact_type = 'VISION_CORE_CHAIN_DB_DIRECTORY'
                classification = Get-ProvisionalCoreClassification $_.FullName
                file_count_top_level = $files.Count
                last_write_utc = $_.LastWriteTimeUtc.ToString('o')
                location = Convert-ToLogicalPath $_.FullName
                opened_by_census = $false
                total_bytes_top_level = $topLevelBytes
            })
        }
}

$strictStores = [System.Collections.Generic.List[object]]::new()
foreach ($root in $roots) {
    Get-ChildItem -LiteralPath $root -Directory -Recurse -Force -Filter 'store-v2.sled' `
        -ErrorAction SilentlyContinue | ForEach-Object {
            $strictStores.Add([pscustomobject]@{
                artifact_type = 'STRICT_STORE_V2_DIRECTORY'
                classification = 'UNSUPPORTED_OR_UNKNOWN'
                last_write_utc = $_.LastWriteTimeUtc.ToString('o')
                location = Convert-ToLogicalPath $_.FullName
                opened_by_census = $false
            })
        }
}

$legacyDatabases = [System.Collections.Generic.List[object]]::new()
Get-ChildItem -LiteralPath $visionRoot -File -Recurse -Force -Filter 'db' `
    -ErrorAction SilentlyContinue | Where-Object {
        $_.DirectoryName -match '(?i)(vision_data_|backup_old_chain|constellation)'
    } | ForEach-Object {
        $classification = if ($_.FullName -match '(?i)VisionNode-Constellation-v3') {
            'CONSTELLATION_SYNTHETIC_TESTNET'
        } elseif ($_.FullName -eq 'C:\Vision\vision-node\vision node\backup_old_chain_20260126_195907\vision_data_7070\db') {
            'OLD_VISION_NODE_TESTNET'
        } else {
            'UNSUPPORTED_OR_UNKNOWN'
        }
        $legacyDatabases.Add([pscustomobject]@{
            artifact_type = 'LEGACY_DATABASE_FILE'
            classification = $classification
            last_write_utc = $_.LastWriteTimeUtc.ToString('o')
            location = Convert-ToLogicalPath $_.FullName
            opened_by_census = $false
            sha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash.ToLowerInvariant()
            size_bytes = [uint64]$_.Length
        })
    }

$binaries = [System.Collections.Generic.List[object]]::new()
foreach ($root in $roots) {
    Get-ChildItem -LiteralPath $root -File -Recurse -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '(?i)^(vision[-_]core|vision[-_]node|visionnode|constellation).*\.exe$' } |
        ForEach-Object {
            $binaries.Add([pscustomobject]@{
                artifact_type = 'VISION_EXECUTABLE'
                last_write_utc = $_.LastWriteTimeUtc.ToString('o')
                location = Convert-ToLogicalPath $_.FullName
                sha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash.ToLowerInvariant()
                size_bytes = [uint64]$_.Length
            })
        }
}

$exactProcesses = @(Get-CimInstance Win32_Process | Where-Object {
    $_.Name -match '(?i)^vision(_desktop_lib|[-_]core|[-_]node|constellation)'
})
$nodeProcesses = @($exactProcesses | Where-Object {
    $_.Name -match '(?i)^(vision[-_]core|vision[-_]node|visionnode|constellation)'
})
$nodeProcessIds = @($nodeProcesses | ForEach-Object { $_.ProcessId })
$listeners = @()
if ($nodeProcessIds.Count) {
    $listeners = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
        Where-Object { $_.OwningProcess -in $nodeProcessIds })
}
$services = @(Get-CimInstance Win32_Service | Where-Object {
    $_.Name -match '(?i)^(vision|constellation)' -or
    $_.DisplayName -match '(?i)^(vision|constellation)'
})
$tasks = @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object {
    $_.TaskName -match '(?i)^(vision|constellation)' -or
    $_.TaskPath -match '(?i)\\(vision|constellation)'
})
$firewallRules = @(Get-NetFirewallRule -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match '(?i)^vision|^constellation' })

$chainPath = Join-Path $output 'VISION_STRICT_HEIGHT_V1_6_LOCAL_CHAIN_DATABASES.csv'
$strictPath = Join-Path $output 'VISION_STRICT_HEIGHT_V1_6_LOCAL_STRICT_STORES.csv'
$legacyPath = Join-Path $output 'VISION_STRICT_HEIGHT_V1_6_LOCAL_LEGACY_DATABASES.csv'
$binaryPath = Join-Path $output 'VISION_STRICT_HEIGHT_V1_6_LOCAL_BINARIES.csv'

$chainDirectories | Sort-Object location | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $chainPath
$strictStores | Sort-Object location | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $strictPath
$legacyDatabases | Sort-Object location | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $legacyPath
$binaries | Sort-Object location | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $binaryPath

$summary = [ordered]@{
    binary_count = $binaries.Count
    chain_database_directory_count = $chainDirectories.Count
    census_tool = 'strict_height_local_census_inventory.ps1'
    exact_vision_process_count = $exactProcesses.Count
    filesystem_roots_searched = @('C:\Vision', '$USER_PROFILE')
    firewall_rule_count = $firewallRules.Count
    generated_at_utc = [DateTime]::UtcNow.ToString('o')
    legacy_database_file_count = $legacyDatabases.Count
    node_listener_count = $listeners.Count
    node_process_count = $nodeProcesses.Count
    opened_database_count = 0
    scheduled_task_count = $tasks.Count
    service_count = $services.Count
    strict_store_directory_count = $strictStores.Count
}
$summaryPath = Join-Path $output 'VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_SUMMARY.json'
$summary | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 -LiteralPath $summaryPath

$outputs = @($chainPath, $strictPath, $legacyPath, $binaryPath, $summaryPath)
$hashRows = foreach ($path in $outputs) {
    $item = Get-Item -LiteralPath $path
    [pscustomobject]@{
        file = $item.Name
        sha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLowerInvariant()
        size_bytes = [uint64]$item.Length
    }
}
$hashPath = Join-Path $output 'VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_OUTPUT_SHA256.csv'
$hashRows | Sort-Object file | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $hashPath

$summary
$hashRows | Format-Table -AutoSize
