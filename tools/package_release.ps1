param(
    [string]$OutDir = "dist",
    [string]$ExeName = "Slotbound.exe",
    [switch]$DisableDevSwitches
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$projDir = Join-Path $root 'project'
$runtimeDir = Join-Path $root 'runtime\love-11.5-win64'
$distDir = if ([System.IO.Path]::IsPathRooted($OutDir)) { $OutDir } else { Join-Path $root $OutDir }

if (!(Test-Path -LiteralPath (Join-Path $runtimeDir 'love.exe'))) {
    throw "LÖVE 11.5 runtime not found at $runtimeDir"
}

if (Test-Path -LiteralPath $distDir) {
    Remove-Item -Recurse -Force -LiteralPath $distDir
}
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

$staging = Join-Path ([System.IO.Path]::GetTempPath()) ("slotbound_pkg_" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $staging | Out-Null

try {
    Write-Host "[1/4] Staging project source & assets..."
    Copy-Item -Recurse -Force (Join-Path $projDir '*') $staging

    # Remove dev-only / non-game files from .love archive
    foreach ($rm in @('native', '.luarc.json', 'errorlog.txt', 'dev_lifecycle.log', 'dev_last_error.log')) {
        $p = Join-Path $staging $rm
        if (Test-Path -LiteralPath $p) { Remove-Item -Recurse -Force -LiteralPath $p }
    }

    if ($DisableDevSwitches) {
        $cfgPath = Join-Path $staging 'src\dev_config.lua'
        if (Test-Path -LiteralPath $cfgPath) {
            $txt = Get-Content -Raw -Encoding UTF8 -LiteralPath $cfgPath
            $txt = $txt -replace 'M\.ENABLE_DEV_OVERLAY\s*=\s*true', 'M.ENABLE_DEV_OVERLAY = false'
            [System.IO.File]::WriteAllText($cfgPath, $txt, [System.Text.UTF8Encoding]::new($false))
        }
    }

    Write-Host "[2/4] Creating Slotbound.love archive..."
    $loveZip = Join-Path $staging 'Slotbound.love'
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::Open($loveZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $files = Get-ChildItem -Recurse -File -LiteralPath $staging | Where-Object { $_.FullName -ne $loveZip }
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($staging.Length + 1).Replace('\', '/')
            # Store media uncompressed for instant startup; compress text/Lua/JSON
            $level = if ($f.Extension -in @('.png', '.ogg', '.mp3')) {
                [System.IO.Compression.CompressionLevel]::NoCompression
            } else {
                [System.IO.Compression.CompressionLevel]::Fastest
            }
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $rel, $level) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }

    Write-Host "[3/4] Fusing love.exe + Slotbound.love -> $ExeName..."
    $exeOut = Join-Path $distDir $ExeName
    $loveBytes = [System.IO.File]::ReadAllBytes((Join-Path $runtimeDir 'love.exe'))
    $archiveBytes = [System.IO.File]::ReadAllBytes($loveZip)
    $fs = [System.IO.File]::Open($exeOut, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
    try {
        $fs.Write($loveBytes, 0, $loveBytes.Length)
        $fs.Write($archiveBytes, 0, $archiveBytes.Length)
    } finally {
        $fs.Dispose()
    }

    Write-Host "[4/4] Copying runtime DLLs, ANGLE & slotbound_luck.dll..."
    $runtimeFiles = @(
        'love.dll', 'lua51.dll', 'SDL2.dll', 'OpenAL32.dll', 'mpg123.dll',
        'msvcp120.dll', 'msvcr120.dll', 'libEGL.dll', 'libGLESv2.dll',
        'license.txt', 'ANGLE-LICENSE.txt', 'ANGLE-ELECTRON-LICENSE.txt', 'ANGLE-PROVENANCE.md'
    )
    foreach ($rf in $runtimeFiles) {
        $srcF = Join-Path $runtimeDir $rf
        if (Test-Path -LiteralPath $srcF) {
            Copy-Item -Force -LiteralPath $srcF (Join-Path $distDir $rf)
        }
    }
    Copy-Item -Force -LiteralPath (Join-Path $projDir 'native\slotbound_luck.dll') (Join-Path $distDir 'slotbound_luck.dll')

    $distSize = [math]::Round(((Get-ChildItem -Recurse -File -LiteralPath $distDir | Measure-Object Length -Sum).Sum / 1MB), 2)
    Write-Host "[DONE] Standalone release built at: $distDir ($distSize MB)"
} finally {
    if (Test-Path -LiteralPath $staging) { Remove-Item -Recurse -Force -LiteralPath $staging }
}
