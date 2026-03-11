$eth = Get-NetAdapter -Physical | Where-Object { $_.InterfaceDescription -notmatch "Wi-Fi|Wireless" }
$enabled = $false
foreach ($n in $eth) {
  $out = netsh lan show profiles interface="$($n.Name)" 2>&1
  if ($out -match 'OneX\s*:\s*Enabled') { $enabled = $true; break }
}
if ($enabled) { exit 0 } else { exit 1 }