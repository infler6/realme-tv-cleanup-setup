[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AdbPath,
    [Parameter(Mandatory)][string]$Target,
    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) ('TV-Backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss')))
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $AdbPath -PathType Leaf)) { throw 'ADB executable not found.' }
$state = & $AdbPath -s $Target get-state
if ($LASTEXITCODE -ne 0 -or ($state -join '').Trim() -ne 'device') { throw 'ADB target unavailable or unauthorized.' }
if (Test-Path -LiteralPath $OutputDirectory) { throw 'Backup directory already exists. Choose a new path.' }
New-Item -ItemType Directory -Path $OutputDirectory | Out-Null

$queries = [ordered]@{
    'packages.txt' = @('pm','list','packages','--user','0')
    'disabled-packages.txt' = @('pm','list','packages','-d','--user','0')
    'home-before.txt' = @('cmd','package','resolve-activity','--brief','-a','android.intent.action.MAIN','-c','android.intent.category.HOME')
    'properties.txt' = @('getprop')
    'settings-global.txt' = @('settings','list','global')
    'settings-system.txt' = @('settings','list','system')
    'settings-secure.txt' = @('settings','list','secure')
}
foreach ($name in $queries.Keys) {
    $tokens = $queries[$name]
    $output = & $AdbPath -s $Target shell @tokens
    if ($LASTEXITCODE -ne 0) { throw "Backup incomplete: $name" }
    $output | Set-Content -LiteralPath (Join-Path $OutputDirectory $name) -Encoding UTF8
}
Write-Host 'Private inventory saved. Keep it out of Git and do not share unredacted output.'
