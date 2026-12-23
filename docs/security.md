# Security verification

Network ADB is needed only while configuring the TV. Keep it confined to your trusted local network.

The original TCP check initially returned True even after attempts to turn off debugging in Settings. The successful fix was the following command sequence, with the address generalized.

```powershell
& $adb -s $target shell "settings put global adb_wifi_enabled 0; settings put global adb_enabled 0"
Start-Sleep -Seconds 3
Test-NetConnection $tvIp -Port 5555 | Select-Object RemotePort,TcpTestSucceeded
```

Observed result (private address removed):

```text
RemotePort TcpTestSucceeded
---------- ----------------
      5555            False
```

The command may disconnect ADB as expected. A dropped connection alone does not prove the listener is closed.

## Recommended final checks

The following steps are recommended to strengthen the verification. They were not all separately demonstrated in the original session.

1. Ensure the TV remains awake and reachable on its current network address.
2. In Developer options, switch off USB debugging, Network/ADB debugging and Wireless debugging where present. Revoke USB debugging authorizations.
3. Before closing Wireless debugging, if it advertises a separate TLS connection port, record it privately using adb mdns services. Check that port separately afterward.
4. Restart the TV, confirm CleanYourTV opens with the remote and verify the port again.
5. Confirm that streaming and needed HDMI, Live TV, voice and casting functions work. Recheck firmware updates when convenient.

The observed False confirms a TCP connection to port 5555 failed at that moment from the Windows PC. It is not evidence that every possible debug endpoint is closed, that the TV was reachable throughout the check, or that closure persists after reboot.

Use [Verify-ADBClosed.ps1](../scripts/Verify-ADBClosed.ps1) for a read-only TCP check, optionally with other known debug ports. It cannot prove the device's settings or identity.

Do not commit raw ADB dumps, Wi-Fi names, IP/MAC addresses, device serials, pairing codes, debug keys or screenshots containing them. Do not forward the debug port to the Internet.
