param([switch]$KeepArtifacts)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    & python tools/verify_source_equivalence.py --project project --runtime runtime/love-11.5-win64 --skip-bytecode-diff
    if ($LASTEXITCODE -ne 0) { throw 'Source compilation / static gate check failed' }

    $reportDir = Join-Path $PSScriptRoot 'analysis'
    New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
    $smokeReport = Join-Path $reportDir 'verify_smoke_report.lua'
    $smokeLog = Join-Path $reportDir 'verify_smoke_runtime.log'
    if (Test-Path -LiteralPath $smokeReport) { Remove-Item -LiteralPath $smokeReport }
    $errLog = Join-Path $PSScriptRoot 'project\errorlog.txt'
    if (Test-Path -LiteralPath $errLog) { Remove-Item -LiteralPath $errLog }

    # 使用相对路径（启动时 dev_config 会将进程工作目录切到 project/），兼容任意中英文路径
    & .\runtime\love-11.5-win64\lovec.exe .\project "--verify-script=../tools/verify_smoke.lua" "--verify-report=../analysis/verify_smoke_report.lua" "--verify-shots=../analysis" *> $smokeLog
    if ($LASTEXITCODE -ne 0) { throw "Runtime integration test exited with $LASTEXITCODE" }
    if (!(Test-Path -LiteralPath $smokeReport) -or (Get-Content -LiteralPath $smokeReport -Raw) -notmatch 'passed = true') {
        throw 'Runtime integration test did not pass'
    }
    if (Test-Path -LiteralPath $errLog) { Remove-Item -LiteralPath $errLog }
    if (!$KeepArtifacts) {
        Get-ChildItem -Path $reportDir -Filter 'verify_*.png' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
        foreach ($tmp in @($smokeLog, $smokeReport)) {
            if (Test-Path -LiteralPath $tmp) { Remove-Item -Force -LiteralPath $tmp }
        }
    }
    Write-Host '[PASS] 2000-frame multi-wave integration, native luck, save roundtrip & worker thread test passed!'
} finally { Pop-Location }
