# Quick git add + commit + push
# Usage: .\push.ps1 "commit message"
# ASCII-only to avoid Windows PowerShell 5.1 encoding issues.

param(
    [string]$Message = "update"
)

# 1. Refresh gallery.json
$refreshScript = Join-Path $PSScriptRoot "refresh-gallery.ps1"
if (Test-Path $refreshScript) {
    Write-Host "Refreshing gallery.json..." -ForegroundColor Cyan
    & $refreshScript
}

Write-Host "Staging files..." -ForegroundColor Cyan
git add .

$status = git status --porcelain
if (-not $status) {
    Write-Host "Nothing to commit." -ForegroundColor Yellow
    exit 0
}

Write-Host "Committing: $Message" -ForegroundColor Cyan
git commit -m "$Message"

Write-Host "Pushing to GitHub..." -ForegroundColor Cyan
git push

Write-Host "Done. Site will update in ~30-60 seconds." -ForegroundColor Green
