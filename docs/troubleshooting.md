# Troubleshooting: actual session

## Build errors

| Observation | Cause | Resolution |
| --- | --- | --- |
| gradlew.bat was not found | Command initially ran at the repository root | Locate wrapper inside launcher |
| SDK location not found | Local build lacked Android SDK | Build in GitHub Actions |
| Failed to find package 'tools' | First cloud workflow used an outdated SDK setup action | Use hosted SDK directly, install platform 34/build-tools 34.0.0 |
| Successful Gradle build and artifact upload | Corrected cloud workflow | Extract APK and sideload with ADB |

See the [installation guide](installation.md) for the successful build link.

## Physical Home button initially stopped working

The new launcher could open directly, but setting its Home preference reported Success while Android still resolved the Google launcher. Disabling only the stock launcher then caused Home to resolve to com.google.android.tungsten.setupwraith/.RecoveryActivity. The remote Home button did not work.

The stock launcher was immediately re-enabled and the original Home component restored. The user confirmed Home worked again. See [recovery](recovery.md).

The following read-only diagnostic captured the remote key on the actual device:

```powershell
& $adb -s $target shell getevent -l
```

Press Home once, then Ctrl+C. The captured event was KEY_HOMEPAGE DOWN and UP. This showed the remote sent a physical Home signal. It did not by itself guarantee Android's key mapping on all firmware.

## Wi-Fi and firmware preflight

Disabling setupwraith can remove a saved Wi-Fi network if it owns that configuration. Google TV can also have casting or system stability dependencies. Do not assume these checks make package changes universally safe.

The actual Wi-Fi check was:

```powershell
& $adb -s $target shell dumpsys wifi | Select-String -Pattern "cname="
```

The owner fields visible in the session were android.uid.system:1000. No setupwraith owner appeared in the shown results. This was the basis for proceeding on this TV. If the output is empty, incomplete, or shows setupwraith, stop and keep the stock configuration. Do not publish the full dump.

Additional recommended preflight (not verified during the original session):

```powershell
& $adb -s $target shell am get-current-user
& $adb -s $target shell pm list users
& $adb -s $target shell pm list packages --user 0 com.smartdevice.global.service
& $adb -s $target shell cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

If com.smartdevice.global.service exists together with multiple users, upstream warns about crashes when launcherx is disabled. Keep stock Home and follow [upstream troubleshooting](https://github.com/Gathin23/cleanyourtv/blob/main/docs/TROUBLESHOOTING.md), which describes stock-home redirection on affected firmware. Use the exact upstream device guidance and a reliable recovery path.

## Final handover (historical record)

On this particular TV, the owner had confirmed the replacement launcher could open. After restoring stock Home and checking Wi-Fi, the final sequence launched CleanYourTV, disabled launcherx and setupwraith for user 0, set Home and queried resolution:

```powershell
& $adb -s $target shell am start -W -n com.gathin.tvhome/.MainActivity
& $adb -s $target shell pm disable-user --user 0 com.google.android.apps.tv.launcherx
& $adb -s $target shell pm disable-user --user 0 com.google.android.tungsten.setupwraith
& $adb -s $target shell cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity
& $adb -s $target shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

**This is a record of what happened. Do not copy and run it as a batch on another device.** The original sequence did not automatically roll back if a command failed. A safer reproduction must stop after a failed launch, failed package operation or incorrect final resolution, and restore the known stock Home immediately. Keep ADB reachable. The separate recovery helper wraps restoration of the known stock Home, but is untested on actual hardware. No automatic disabling helper is supplied.

Observed final output:

```text
Status: ok
Package com.google.android.apps.tv.launcherx new state: disabled-user
Package com.google.android.tungsten.setupwraith new state: disabled-user
Success
com.gathin.tvhome/.MainActivity
```

The physical Home button was tested afterward and the owner confirmed that it opened CleanYourTV. No separate cold-boot verification was recorded.
