# PowerShell helpers

These newly authored helpers reproduce the intent of the individual commands used during the deployment. They have not been run against a real TV as complete scripts. Review them, use the provided documentation and test one stage at a time.

Run from the repository root on Windows using your existing Android Platform-Tools.
```powershell
$adb = Join-Path $env:USERPROFILE 'TV-Tools\platform-tools\adb.exe'
$tvIp = Read-Host 'TV LAN address'
$target = "${tvIp}:5555"
& $adb connect $target
```

| Script | What it does |
| --- | --- |
| Backup-TV.ps1 | Saves private package and settings inventory locally |
| Install-Launcher.ps1 | Installs a user-provided APK, then opens the activity |
| Restore-Home.ps1 | Attempts to restore the exact original Google TV Home on this model |
| Verify-ADBClosed.ps1 | Checks the specified port(s) without changing the TV |

```powershell
.\scripts\Backup-TV.ps1 -AdbPath $adb -Target $target
.\scripts\Install-Launcher.ps1 -AdbPath $adb -Target $target -ApkPath 'C:\path\to\app-debug.apk'
.\scripts\Restore-Home.ps1 -AdbPath $adb -Target $target -Confirm
.\scripts\Verify-ADBClosed.ps1 -TvAddress $tvIp
```

There is intentionally no automatic system-package disabling script. The [historical handover](../docs/troubleshooting.md) involved a sensitive firmware-dependent package, so use the documented checks and restore procedure. No private backup or raw logs belong in Git.
