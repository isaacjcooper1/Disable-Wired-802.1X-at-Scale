$eth = Get-NetAdapter -Physical | Where-Object { $_.InterfaceDescription -notmatch "Wi-Fi|Wireless" }
foreach ($nic in $eth) {
  try {
    netsh lan set profileparameter interface="$($nic.Name)" oneXEnabled=yes oneXEnforced=yes | Out-Null
    Write-Host "Re-enabled 802.1X on $($nic.Name)"
  } catch {
    Write-Warning "Failed to re-enable on $($nic.Name): $_"
  }
}