$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskVsWhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (!(Test-Path -LiteralPath $taskVsWhere)) { throw 'Visual Studio Build Tools with C++ is required.' }
$taskVsRoot = & $taskVsWhere -latest -products '*' -property installationPath
$taskDevShell = Join-Path $taskVsRoot 'Common7\Tools\Launch-VsDevShell.ps1'
& $taskDevShell -Arch amd64 -HostArch amd64 -SkipAutomaticLocation | Out-Null
$taskOut = Join-Path $taskRoot 'project\native'
New-Item -ItemType Directory -Force -Path $taskOut | Out-Null
Push-Location $taskOut
try {
    & cl.exe /nologo /LD /O2 /fp:precise /W4 /Brepro (Join-Path $taskRoot 'native\slotbound_luck.c') /Fe:slotbound_luck.dll /link /BREPRO
    if ($LASTEXITCODE -ne 0) { throw 'Native compilation failed.' }
    foreach ($ext in @('slotbound_luck.obj', 'slotbound_luck.lib', 'slotbound_luck.exp')) {
        if (Test-Path -LiteralPath $ext) { Remove-Item -Force -LiteralPath $ext }
    }
    Write-Host '[PASS] Rebuilt deterministic project/native/slotbound_luck.dll'
} finally { Pop-Location }
