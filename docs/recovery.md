# Recovery

Use recovery immediately if Home stops working, opens a setup/recovery activity, or the launcher crashes. Keep the TV powered on and its network ADB connection available until the working Home is confirmed.

If debugging was already closed, enable it again on the TV through Settings > Developer options and reconnect from the local network. If Settings cannot be reached, consult the TV manufacturer's recovery instructions. Never expose ADB by port-forwarding it through a router.

## Restore original Google TV Home

These commands match the stock component identified in the session. The first recovery during testing successfully re-enabled the stock launcher and restored Home before setupwraith was disabled. Re-enabling setupwraith below is an additional recommended restoration step for the final changed state.

```powershell
& $adb -s $target shell pm enable --user 0 com.google.android.apps.tv.launcherx
& $adb -s $target shell pm enable --user 0 com.google.android.tungsten.setupwraith
& $adb -s $target shell cmd package set-home-activity --user 0 com.google.android.apps.tv.launcherx/.home.HomeActivity
& $adb -s $target shell am start -W -n com.google.android.apps.tv.launcherx/.home.HomeActivity
& $adb -s $target shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

Expected resolution on the documented firmware: com.google.android.apps.tv.launcherx/.home.HomeActivity. Verify the physical Home button. If resolution differs, inspect the Home candidates instead of guessing.

The optional [Restore-Home.ps1](../scripts/Restore-Home.ps1) wraps the same intended restoration (not tested as a script).

## Restore other disabled apps

Use the original backup and restore only packages that changed from enabled to disabled during your own cleanup. Do not re-enable every package returned by the disabled list, since some were already disabled by the TV or user before the project.

After stock Home is confirmed working, CleanYourTV can remain installed or be removed through the TV's Apps settings if desired. Removing it can delete its launcher preferences. Never uninstall the active replacement before confirming the stock launcher works.

If ADB cannot connect, try reconnecting on the same network, check the IP and TV authorization, and review the [upstream recovery guide](https://github.com/Gathin23/cleanyourtv/blob/main/docs/restore.md). A factory reset is a last resort and erases user data. Back up anything important first.
