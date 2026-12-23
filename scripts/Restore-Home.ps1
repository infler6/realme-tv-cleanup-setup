[CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][string]$AdbPath,
    [Parameter(Mandatory)][string]$Target
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $AdbPath -PathType Leaf)) { throw 'ADB executable not found.' }
$state = & $AdbPath -s $Target get-state
if ($LASTEXITCODE -ne 0 -or ($state -join '').Trim() -ne 'device') { throw 'ADB target unavailable or unauthorized.' }
$user = & $AdbPath -s $Target shell am get-current-user
if ($LASTEXITCODE -ne 0 -or ($user -join '').Trim() -ne '0') { throw 'This restoration targets Android user 0 only.' }
$stock = 'com.google.android.apps.tv.launcherx/.home.HomeActivity'
if ($PSCmdlet.ShouldProcess($Target, 'Restore Google TV stock Home and re-enable setupwraith for user 0')) {
    # Enable stock Home first so an available fallback is restored before setupwraith.
    & $AdbPath -s $Target shell pm enable --user 0 com.google.android.apps.tv.launcherx
    if ($LASTEXITCODE -ne 0) { throw 'Could not re-enable stock launcher.' }
    & $AdbPath -s $Target shell pm enable --user 0 com.google.android.tungsten.setupwraith
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Could not re-enable setup component. Review the device manually.' }
    & $AdbPath -s $Target shell cmd package set-home-activity --user 0 $stock
    if ($LASTEXITCODE -ne 0) { throw 'Could not set stock Home. Keep ADB enabled.' }
    & $AdbPath -s $Target shell am start -W -n $stock
    if ($LASTEXITCODE -ne 0) { throw 'Stock Home start failed. Keep ADB enabled.' }
    $resolved = & $AdbPath -s $Target shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
    $resolved | Write-Output
    if ($LASTEXITCODE -ne 0 -or ($resolved | Select-Object -Last 1).Trim() -notin @($stock,'com.google.android.apps.tv.launcherx/com.google.android.apps.tv.launcherx.home.HomeActivity')) {
        throw 'Home resolution differs from expected stock component. Keep ADB enabled.'
    }
    Write-Host 'Verify the physical Home button before closing debugging.'
}
