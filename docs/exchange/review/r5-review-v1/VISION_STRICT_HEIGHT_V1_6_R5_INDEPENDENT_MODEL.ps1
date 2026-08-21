# Vision-Core v1.6-r5 fresh independent authority-surface model.
# Review-only: reads raw exported documentation and opens no database.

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
        Status=$(if($Expected -ceq $Actual){'PASS'}else{'FAIL'})
    })
}

function Get-MarkdownLinks {
    param([string]$Text)
    $out = [System.Collections.Generic.List[object]]::new()
    foreach($match in [regex]::Matches($Text,'\[(?<label>[^\]]+)\]\((?<target>[^)\s]+)\)')) {
        $target = $match.Groups['target'].Value.Replace('\','/').Split('#')[0]
        while($target.StartsWith('./')){$target=$target.Substring(2)}
        $out.Add([pscustomobject]@{
            Label=$match.Groups['label'].Value
            Target=$target
        })
    }
    return @($out)
}

function Get-Sha256Lower {
    param([string]$Path)
    return (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

$ExportRoot = Split-Path -Parent $DocsRoot
$IndexPath = Join-Path $DocsRoot 'exchange\README.md'
$AdrPath = Join-Path $DocsRoot 'DECISIONS\0016_strict_parent_relative_height.md'
$ConsensusPath = Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md'
$R3RolloutPath = Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md'
$HistoricalRolloutPath = Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md'
$R3DowngradePath = Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md'
$R3IncidentPath = Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md'
$CurrentStatusPath = Join-Path $DocsRoot 'CURRENT_STATUS.md'
$R5PackagePath = Join-Path $DocsRoot 'exchange\VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R5.md'
$ManifestPath = Join-Path $DocsRoot 'exchange\review\VISION_STRICT_HEIGHT_V1_6_R5_REVIEW_INPUT_SHA256.txt'

$Index = Get-Content -Raw -LiteralPath $IndexPath
$Adr = Get-Content -Raw -LiteralPath $AdrPath
$Consensus = Get-Content -Raw -LiteralPath $ConsensusPath
$R3Rollout = Get-Content -Raw -LiteralPath $R3RolloutPath
$HistoricalRollout = Get-Content -Raw -LiteralPath $HistoricalRolloutPath
$R3Downgrade = Get-Content -Raw -LiteralPath $R3DowngradePath
$R3Incident = Get-Content -Raw -LiteralPath $R3IncidentPath
$CurrentStatus = Get-Content -Raw -LiteralPath $CurrentStatusPath
$R5Package = Get-Content -Raw -LiteralPath $R5PackagePath
$Links = @(Get-MarkdownLinks $Index)

$CurrentTarget='VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md'
$HistoricalTargets=@(
    'VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md',
    'VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R2.md',
    'VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R2.md'
)
$CurrentLinks=@($Links | Where-Object {$_.Target -ieq $CurrentTarget})
$HistoricalLinks=@($Links | Where-Object {$_.Target -iin $HistoricalTargets})
$UnlabeledHistorical=@($HistoricalLinks | Where-Object {$_.Label -notmatch '(?i)^Historical/non-governing\b'})
$GenericLegacy=@($Links | Where-Object {
    $_.Target -ieq 'VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md' -and
    $_.Label -match '(?i)^(current\s+|current normative\s+)?strict-height rollout and recovery plan v1\.6$'
})

Add-Check 'IND-R5-AUTH-001' 'index' 'OneCurrentR3' $(if($CurrentLinks.Count -eq 1){'OneCurrentR3'}else{"Count=$($CurrentLinks.Count)"})
Add-Check 'IND-R5-AUTH-002' 'index' 'CurrentNormativeLabel' $(if($CurrentLinks.Count -eq 1 -and $CurrentLinks[0].Label -ceq 'Current normative strict-height rollout and recovery plan v1.6-r3'){'CurrentNormativeLabel'}else{'MissingOrChanged'})
Add-Check 'IND-R5-AUTH-003' 'index' 'ThreeHistoricalLinks' $(if($HistoricalLinks.Count -eq 3){'ThreeHistoricalLinks'}else{"Count=$($HistoricalLinks.Count)"})
Add-Check 'IND-R5-AUTH-004' 'index' 'AllHistoricalNonGoverning' $(if($UnlabeledHistorical.Count -eq 0){'AllHistoricalNonGoverning'}else{"Unlabeled=$($UnlabeledHistorical.Count)"})
Add-Check 'IND-R5-AUTH-005' 'index' 'NoGenericLegacy' $(if($GenericLegacy.Count -eq 0){'NoGenericLegacy'}else{"GenericLegacy=$($GenericLegacy.Count)"})
Add-Check 'IND-R5-AUTH-006' 'index' 'NoDuplicateHistoricalTarget' $(if((@($HistoricalLinks | Group-Object Target | Where-Object Count -ne 1)).Count -eq 0){'NoDuplicateHistoricalTarget'}else{'DuplicateOrMissing'})

Add-Check 'IND-R5-AUTH-007' 'adr' 'HistoricalLegacyRollout' $(if($Adr -match '\[historical/non-governing v1\.6-r2 rollout and recovery plan\]\(\.\./exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN\.md\)'){'HistoricalLegacyRollout'}else{'Missing'})
Add-Check 'IND-R5-AUTH-008' 'adr' 'R3Normative' $(if($Adr -match '\[normative v1\.6-r3 rollout/recovery plan\]' -and $Adr -match '\[normative v1\.6-r3 downgrade prevention\]' -and $Adr -match '\[normative v1\.6-r3 incident runbook\]'){'R3Normative'}else{'Missing'})
Add-Check 'IND-R5-AUTH-009' 'adr' 'R2DoesNotGovern' $(if($Adr -match 'r2 downgrade and\s+incident documents are retained only as historical owner-accepted evidence;\s+they do not govern the correction object'){'R2DoesNotGovern'}else{'Missing'})
Add-Check 'IND-R5-AUTH-010' 'consensus' 'R3Normative' $(if($Consensus -match '\[Downgrade Prevention r3\]\(VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3\.md\)' -and $Consensus -match '\[Incident Response Runbook r3\]\(VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3\.md\)'){'R3Normative'}else{'Missing'})
Add-Check 'IND-R5-AUTH-011' 'rollout' 'R3Normative' $(if($R3Rollout -match '\[mechanical downgrade prevention r3\]\(VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3\.md\)' -and $R3Rollout -match '\[incident response runbook r3\]\(VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3\.md\)'){'R3Normative'}else{'Missing'})
Add-Check 'IND-R5-AUTH-012' 'history' 'HistoricalR2BytesRetained' $(if($HistoricalRollout -match 'governed by three normative documents' -and $HistoricalRollout -match 'downgrade prevention r2' -and $HistoricalRollout -match 'incident response runbook r2'){'HistoricalR2BytesRetained'}else{'UnexpectedRewrite'})
Add-Check 'IND-R5-AUTH-013' 'history' 'ExpectedHistoricalSha256' $(if((Get-Sha256Lower $HistoricalRolloutPath) -ceq 'b351da4decb6b103f5e35567bc8938eeb171f1b2e702adb94080e7803c16a90f'){'ExpectedHistoricalSha256'}else{'Mismatch'})

$ManifestLines=@(Get-Content -LiteralPath $ManifestPath | Where-Object {$_ -and -not $_.StartsWith('#')})
$ManifestMap=@{}
$ManifestFailures=[System.Collections.Generic.List[string]]::new()
foreach($line in $ManifestLines){
    if($line -notmatch '^([0-9a-f]{64})  (.+)$'){$ManifestFailures.Add("Malformed:$line");continue}
    $expected=$Matches[1]; $rel=$Matches[2]; $ManifestMap[$rel]=$expected
    $path=Join-Path $ExportRoot ($rel.Replace('/','\'))
    if(-not (Test-Path -LiteralPath $path -PathType Leaf)){$ManifestFailures.Add("Missing:$rel");continue}
    if((Get-Sha256Lower $path) -cne $expected){$ManifestFailures.Add("Mismatch:$rel")}
}
$RequiredManifestPaths=@(
    'docs/exchange/README.md',
    'docs/DECISIONS/0016_strict_parent_relative_height.md',
    'docs/exchange/VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R2.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R2.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md',
    'docs/exchange/review/r4-review-v1/VISION_STRICT_HEIGHT_V1_6_R4_INDEPENDENT_MODEL.ps1',
    'docs/exchange/review/strict_height_r5_design_conformance_model.ps1',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R5.md',
    'docs/exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R5.md'
)
$RequiredMissing=@($RequiredManifestPaths | Where-Object {-not $ManifestMap.ContainsKey($_)})
Add-Check 'IND-R5-MAN-001' 'manifest' '47Inputs' $(if($ManifestLines.Count -eq 47){'47Inputs'}else{"Count=$($ManifestLines.Count)"})
Add-Check 'IND-R5-MAN-002' 'manifest' 'AllRawHashesPass' $(if($ManifestFailures.Count -eq 0){'AllRawHashesPass'}else{"Failures=$($ManifestFailures.Count)"})
Add-Check 'IND-R5-MAN-003' 'manifest' 'CompleteAuthoritySurface' $(if($RequiredMissing.Count -eq 0){'CompleteAuthoritySurface'}else{"Missing=$($RequiredMissing.Count)"})
Add-Check 'IND-R5-MAN-004' 'manifest' 'ExpectedManifestSha256' $(if((Get-Sha256Lower $ManifestPath) -ceq '66aa229c4309bc372cc5509418bfd4bd5dd1b8c928bd9ed62de6b521f2f5ac70'){'ExpectedManifestSha256'}else{'Mismatch'})

$R4ReviewRoot=Join-Path $DocsRoot 'exchange\review\r4-review-v1'
$R4ManifestPath=Join-Path $R4ReviewRoot 'PUBLIC_REVIEW_SHA256SUMS.txt'
$R4Failures=[System.Collections.Generic.List[string]]::new()
$R4Lines=@(Get-Content -LiteralPath $R4ManifestPath)
foreach($line in $R4Lines){
    if($line -notmatch '^([0-9a-f]{64})  (.+)$'){$R4Failures.Add("Malformed:$line");continue}
    $p=Join-Path $R4ReviewRoot $Matches[2]
    if(-not (Test-Path -LiteralPath $p -PathType Leaf)){$R4Failures.Add("Missing:$($Matches[2])");continue}
    if((Get-Sha256Lower $p) -cne $Matches[1]){$R4Failures.Add("Mismatch:$($Matches[2])")}
}
Add-Check 'IND-R5-PRES-001' 'r4-evidence' 'SixPreserved' $(if($R4Lines.Count -eq 6 -and $R4Failures.Count -eq 0){'SixPreserved'}else{"Rows=$($R4Lines.Count);Failures=$($R4Failures.Count)"})
Add-Check 'IND-R5-PRES-002' 'r4-evidence' 'ExpectedR4Manifest' $(if((Get-Sha256Lower $R4ManifestPath) -ceq 'd40b0efa55d968cecae9fc70fe952e16301ea9a2792882c85231985be42f6fb6'){'ExpectedR4Manifest'}else{'Mismatch'})
Add-Check 'IND-R5-PRES-003' 'rollout' 'Down001Through012' $(if($R3Rollout -match 'downgrade matrix `DOWN-001` through `DOWN-012` must pass'){'Down001Through012'}else{'Missing'})
Add-Check 'IND-R5-PRES-004' 'capacity' 'PostCopyGatePreserved' $(if($R3Downgrade -match 'actual_post_copy_free_bytes >= minimum_reserve_bytes_after_copy' -and $R3Downgrade -match 'actual_retained_allocated_bytes <= maximum_retained_allocated_bytes'){'PostCopyGatePreserved'}else{'Missing'})
Add-Check 'IND-R5-PRES-005' 'durability' 'DirectoryBarrierPreserved' $(if($R3Downgrade -match 'no-replace atomic rename' -and $R3Downgrade -match 'adapter must report durable success' -and $R3Downgrade -match 'reopens the final marker through the same pinned parent handle'){'DirectoryBarrierPreserved'}else{'Missing'})
Add-Check 'IND-R5-PRES-006' 'incident' 'R3IncidentAuthorityPreserved' $(if($R3Incident -match '`HALT_DECLARED` records immutable `origin_state`' -and $R3Incident -match 'through both configured channels'){'R3IncidentAuthorityPreserved'}else{'Missing'})
Add-Check 'IND-R5-PRES-007' 'status' 'R5PendingReview' $(if($CurrentStatus -match 'r5 candidate changes only navigation and review coverage' -and $CurrentStatus -match 'Fresh\s+independent r5 review'){'R5PendingReview'}else{'Missing'})
Add-Check 'IND-R5-PRES-008' 'status' 'DownstreamNoGo' $(if($CurrentStatus -match 'Core implementation, migration, release-Core merge, deployment, VIS timelocks,\s+and Vision Exchange production remain \*\*NO-GO\*\*'){'DownstreamNoGo'}else{'Missing'})
Add-Check 'IND-R5-PRES-009' 'package' 'ExactApprovalPhrase' $(if($R5Package -match 'APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE'){'ExactApprovalPhrase'}else{'Missing'})
Add-Check 'IND-R5-PRES-010' 'package' 'ImplementationNoGo' $(if($R5Package -match 'Implementation and every downstream action: \*\*NO-GO\*\*'){'ImplementationNoGo'}else{'Missing'})

$Results | Format-Table -AutoSize
$PassCount=@($Results|Where-Object Status -eq 'PASS').Count
$FailCount=@($Results|Where-Object Status -eq 'FAIL').Count
"SUMMARY pass=$PassCount fail=$FailCount total=$($Results.Count)"
if($FailCount -gt 0){exit 1}
