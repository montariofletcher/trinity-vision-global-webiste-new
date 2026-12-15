# Serves the site folder at http://localhost:8080
# Uses Python if available, otherwise npx serve.
$site = Join-Path $PSScriptRoot "..\site"
Set-Location $site
if (Get-Command python -ErrorAction SilentlyContinue) {
    Write-Host "Serving $site at http://localhost:8080 (Ctrl+C to stop)"
    python -m http.server 8080
} elseif (Get-Command npx -ErrorAction SilentlyContinue) {
    npx --yes serve -l 8080 .
} else {
    Write-Error "Install Python or Node.js to preview the site."
}
