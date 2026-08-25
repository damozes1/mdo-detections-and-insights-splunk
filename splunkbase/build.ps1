# build.ps1 - assemble the Splunkbase app package (.spl).
# Reads this repo's dashboard JSON, wraps it as the Dashboard Studio app view,
# validates the app tree, then produces dist/mdo_detections_insights-<version>.spl.
# No secrets and no private tooling - safe to publish.

$ErrorActionPreference = 'Stop'
$here    = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo    = Split-Path -Parent $here
$app     = Join-Path $here 'mdo_detections_insights'
$version = '1.0.0'

# 1. Wrap the dashboard JSON into the Dashboard Studio app view.
$jsonPath = Join-Path $repo 'mdo-splunk-dashboard.json'
$json = Get-Content -Raw -LiteralPath $jsonPath
$null = $json | ConvertFrom-Json
if ($json.Contains(']]>')) { throw 'Dashboard JSON contains ]]> which would break the CDATA wrapper.' }
$viewLabel = 'Microsoft Defender for Office 365 Detections and Insights'
$viewDir = Join-Path $app 'default\data\ui\views'
New-Item -ItemType Directory -Force -Path $viewDir | Out-Null
$view = "<dashboard version=""2"" theme=""light""><label>$viewLabel</label><definition><![CDATA[`n$json`n]]></definition></dashboard>"
[System.IO.File]::WriteAllText((Join-Path $viewDir 'mdo_detections_insights.xml'), $view, (New-Object System.Text.UTF8Encoding($false)))

# 2. Verify the required app files exist.
$need = @(
  'default\app.conf',
  'default\macros.conf',
  'default\data\ui\nav\default.xml',
  'default\data\ui\views\mdo_detections_insights.xml',
  'metadata\default.meta',
  'static\appIcon.png',
  'static\appIcon_2x.png',
  'README.md',
  'LICENSE'
)
foreach ($f in $need) { if (-not (Test-Path (Join-Path $app $f))) { throw "Missing required app file: $f" } }

# 3. Package to a gzipped ustar tar named .spl.
$dist = Join-Path $here 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$spl = Join-Path $dist "mdo_detections_insights-$version.spl"
if (Test-Path $spl) { Remove-Item -LiteralPath $spl }
Push-Location $here
try { tar --format ustar --exclude '._*' --exclude '.DS_Store' -czf $spl 'mdo_detections_insights' }
finally { Pop-Location }

$sha = (Get-FileHash -Algorithm SHA256 -LiteralPath $spl).Hash
Write-Host "Built $spl"
Write-Host "SHA256 $sha"
