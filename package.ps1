$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$tocPath = Join-Path $root 'ForeverChatFilter.toc'

if (-not (Test-Path $tocPath)) {
    throw "ForeverChatFilter.toc not found at $tocPath"
}

$version = '1.0.0'
foreach ($line in Get-Content $tocPath) {
    if ($line -match '^##\s*Version:\s*(.+)$') {
        $version = $Matches[1].Trim()
        break
    }
}

$distDir = Join-Path $root 'dist'
$stageRoot = Join-Path $env:TEMP ("ForeverChatFilter_stage_" + [guid]::NewGuid().ToString('N'))
$addonStage = Join-Path $stageRoot 'ForeverChatFilter'
$zipPath = Join-Path $distDir "ForeverChatFilter-$version.zip"

try {
    New-Item -ItemType Directory -Force -Path $distDir | Out-Null
    New-Item -ItemType Directory -Force -Path $addonStage | Out-Null

    $includeItems = @(
        'ForeverChatFilter.toc',
        'LICENSE',
        'CHANGELOG.md',
        'Core',
        'UI'
    )

    foreach ($item in $includeItems) {
        $src = Join-Path $root $item
        if (Test-Path $src) {
            Copy-Item -Path $src -Destination $addonStage -Recurse -Force
        } else {
            throw "Required release item missing: $item"
        }
    }

    if (Test-Path $zipPath) {
        Remove-Item -Path $zipPath -Force
    }

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $files = Get-ChildItem -Path $addonStage -Recurse -File
        foreach ($file in $files) {
            $rel = $file.FullName.Substring($stageRoot.Length + 1).Replace('\', '/')
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip,
                $file.FullName,
                $rel,
                [System.IO.Compression.CompressionLevel]::Optimal
            ) | Out-Null
        }
    }
    finally {
        $zip.Dispose()
    }

    Write-Host "Built CurseForge release zip: $zipPath"
}
finally {
    if (Test-Path $stageRoot) {
        Remove-Item -Path $stageRoot -Recurse -Force
    }
}
