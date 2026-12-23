[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$AdbPath,
    [Parameter(Mandatory)][string]$Target,
    [Parameter(Mandatory)][string]$ApkPath
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $AdbPath -PathType Leaf)) { throw 'ADB executable not found.' }
if (-not (Test-Path -LiteralPath $ApkPath -PathType Leaf)) { throw 'APK file not found.' }
if ([IO.Path]::GetExtension($ApkPath) -ne '.apk') { throw 'Supply an extracted APK file.' }
$state = & $AdbPath -s $Target get-state
if ($LASTEXITCODE -ne 0 -or ($state -join '').Trim() -ne 'device') { throw 'ADB target unavailable or unauthorized.' }
if ($PSCmdlet.ShouldProcess($Target, 'Install or update the supplied APK and launch CleanYourTV')) {
    $result = & $AdbPath -s $Target install -r $ApkPath
    $result | Write-Output
    if ($LASTEXITCODE -ne 0 -or ($result -notcontains 'Success')) { throw 'Installation failed. Stock Home was left unchanged.' }
    $result = & $AdbPath -s $Target shell am start -W -n com.gathin.tvhome/.MainActivity
    $result | Write-Output
    if ($LASTEXITCODE -ne 0 -or ($result -join [Environment]::NewLine) -notmatch 'Status:\s*ok' -or ($result -join [Environment]::NewLine) -match '(?im)^Error') {
        throw 'Launcher start did not confirm success. Stock Home was left unchanged.'
    }
    Write-Host 'Test the launcher visually and keep original Home enabled.'
}
