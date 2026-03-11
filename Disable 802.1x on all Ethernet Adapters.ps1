$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Re-launching as Administrator..."
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

$ethAdapters = Get-NetAdapter -Physical | Where-Object { $_.InterfaceDescription -notmatch "Wi-Fi|Wireless" }

if (-not $ethAdapters) {
    Write-Host "No physical Ethernet adapters found."
    exit
}

foreach ($nic in $ethAdapters) {
    $name = $nic.Name
    Write-Host "Processing adapter: $name"

    $profiles = (netsh lan show profiles interface="$name") 2>&1

    if ($profiles -match "There is no profile") {
        Write-Host "  No LAN profile found on '$name'. Creating a minimal profile context..."
        netsh lan set autoconfig enabled=yes interface="$name" | Out-Null
    }

    Write-Host "  Disabling 802.1X for '$name' (oneXEnabled=no, oneXEnforced=no)..."
    netsh lan set profileparameter interface="$name" oneXEnabled=no oneXEnforced=no | Out-Null

}

Write-Host "Done. 802.1X has been disabled on all detected Ethernet interfaces."