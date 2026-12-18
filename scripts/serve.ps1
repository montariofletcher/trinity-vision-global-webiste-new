# Serves the site folder at http://localhost:8080 without Docker.
# Reads .env (if present) and writes site/config.js so contact details, EIN and the
# form endpoint show up, the same way the Docker container does.
$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$site = Join-Path $root "site"
$envFile = Join-Path $root ".env"

$vars = @{}
if (Test-Path $envFile) {
    foreach ($line in Get-Content $envFile) {
        if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
            $vars[$Matches[1]] = $Matches[2].Trim().Trim('"').Trim("'")
        }
    }
}
$cfg = [ordered]@{
    ein          = "$($vars['TVG_EIN'])"
    duns         = "$($vars['TVG_DUNS'])"
    samUei       = "$($vars['TVG_SAM_UEI'])"
    cage         = "$($vars['TVG_CAGE'])"
    email        = "$($vars['TVG_EMAIL'])"
    phone        = "$($vars['TVG_PHONE'])"
    address      = "$($vars['TVG_ADDRESS'])"
    formEndpoint = "$($vars['TVG_FORM_ENDPOINT'])"
    assistFormUrl = "$($vars['TVG_ASSISTANCE_FORM_URL'])"
    volunteerFormUrl = "$($vars['TVG_VOLUNTEER_FORM_URL'])"
    sponsorFormUrl = "$($vars['TVG_SPONSOR_FORM_URL'])"
    gaId = "$($vars['TVG_GA_ID'])"
    oneSignalAppId = "$($vars['TVG_ONESIGNAL_APP_ID'])"
    oneSignalSafariWebId = "$($vars['TVG_ONESIGNAL_SAFARI_WEB_ID'])"
}
# An n8n Form URL (/form/...) in TVG_FORM_ENDPOINT is the assistance form, not a webhook
if ($cfg.formEndpoint -like '*/form/*') {
    if (-not $cfg.assistFormUrl) { $cfg.assistFormUrl = $cfg.formEndpoint }
    $cfg.formEndpoint = ''
}
if (-not $cfg.volunteerFormUrl) { $cfg.volunteerFormUrl = 'https://n8n.techsolutionsmadeeasy.com/form/a5e308a3-5f1b-4902-87f3-17f179aaa99d' }
if (-not $cfg.sponsorFormUrl) { $cfg.sponsorFormUrl = 'https://n8n.techsolutionsmadeeasy.com/form/eed71248-95bb-44c5-96e9-a42c673557d3' }
if (-not $cfg.assistFormUrl) { $cfg.assistFormUrl = 'https://n8n.techsolutionsmadeeasy.com/form/ce0f0685-0931-4ff8-a8a5-98afbd79c3b2' }
$json = ($cfg | ConvertTo-Json -Compress) -replace '<', '<'
Set-Content -Path (Join-Path $site "config.js") -Value "window.TVG_CONFIG=$json;" -Encoding UTF8
Write-Host "Wrote site/config.js from .env"

Set-Location $site
if (Get-Command python -ErrorAction SilentlyContinue) {
    Write-Host "Serving $site at http://localhost:8080 (Ctrl+C to stop)"
    python -m http.server 8080
} elseif (Get-Command npx -ErrorAction SilentlyContinue) {
    npx --yes serve -l 8080 .
} else {
    Write-Error "Install Python or Node.js to preview the site."
}
