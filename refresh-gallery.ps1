# Scans media/ folder and generates media/gallery.json
# ASCII-only to avoid Windows PowerShell 5.1 encoding issues.

$ErrorActionPreference = "Stop"
$mediaDir = Join-Path $PSScriptRoot "media"
$outputFile = Join-Path $mediaDir "gallery.json"

if (-not (Test-Path $mediaDir)) {
    Write-Host "media/ folder not found, creating..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $mediaDir | Out-Null
}

$photoExtensions = @('.jpg', '.jpeg', '.png', '.webp', '.gif')
$videoExtensions = @('.mp4', '.webm', '.mov', '.m4v')

$categories = @()

$subfolders = Get-ChildItem -Path $mediaDir -Directory | Sort-Object Name

foreach ($folder in $subfolders) {
    $items = @()
    $files = Get-ChildItem -Path $folder.FullName -File | Sort-Object Name

    foreach ($file in $files) {
        $ext = $file.Extension.ToLower()
        $type = $null
        if ($photoExtensions -contains $ext) { $type = "photo" }
        elseif ($videoExtensions -contains $ext) { $type = "video" }
        else { continue }

        $relativePath = "media/$($folder.Name)/$($file.Name)"
        $items += [ordered]@{
            type = $type
            file = $relativePath
            name = $file.BaseName
        }
    }

    $displayName = $folder.Name -replace '^\d+-', ''
    $displayName = $displayName -replace '-', ' '
    if ($displayName.Length -gt 0) {
        $displayName = $displayName.Substring(0,1).ToUpper() + $displayName.Substring(1)
    }

    $categories += [ordered]@{
        slug = $folder.Name
        name = $displayName
        count = $items.Count
        items = $items
    }
}

$manifest = [ordered]@{
    generated = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
    categories = $categories
}

$json = $manifest | ConvertTo-Json -Depth 10

# Write UTF-8 without BOM via .NET (so browsers parse cleanly)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outputFile, $json, $utf8NoBom)

$totalItems = ($categories | ForEach-Object { $_.count } | Measure-Object -Sum).Sum
Write-Host "OK: gallery.json updated. Categories: $($categories.Count), files: $totalItems" -ForegroundColor Green
