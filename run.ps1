param([switch]$Console, [switch]$Dev)
$ErrorActionPreference = 'Stop'
$exeName = if ($Console) { 'lovec.exe' } else { 'love.exe' }
$taskRuntime = Join-Path $PSScriptRoot ("runtime\love-11.5-win64\" + $exeName)
$taskProject = Join-Path $PSScriptRoot 'project'
$argsList = @($taskProject)
if ($Dev) { $argsList += '--dev' }
if ($Console) {
    & $taskRuntime @argsList
} else {
    $quotedArgs = @('"' + $taskProject + '"')
    if ($Dev) { $quotedArgs += '--dev' }
    Start-Process -FilePath $taskRuntime -ArgumentList $quotedArgs -WorkingDirectory (Split-Path -Parent $taskRuntime)
}
