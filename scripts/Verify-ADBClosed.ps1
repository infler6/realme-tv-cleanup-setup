[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$TvAddress,
    [ValidateRange(1,65535)][int[]]$Ports = @(5555)
)
foreach ($port in $Ports) {
    $result = Test-NetConnection -ComputerName $TvAddress -Port $port -WarningAction SilentlyContinue
    [pscustomobject]@{ RemotePort = $port; TcpTestSucceeded = [bool]$result.TcpTestSucceeded }
    if ($result.TcpTestSucceeded) {
        Write-Warning "Port $port is reachable. Check debugging settings."
    } else {
        Write-Warning "Port $port did not accept a connection. Confirm the TV is awake, reachable, and still at the expected address."
    }
}
