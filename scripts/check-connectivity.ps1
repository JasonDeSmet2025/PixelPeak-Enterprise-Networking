$hosts = @(
    "auth.pixelpeak.test",
    "admin.pixelpeak.test",
    "join.pixelpeak.test",
    "map.pixelpeak.test",
    "jellyfin.pixelpeak.test",
    "mc.pixelpeak.test"
)

Write-Host "========== DNS =========="

foreach ($hostname in $hosts) {
    Resolve-DnsName $hostname -Type A -ErrorAction Continue |
        Select-Object Name, IPAddress
}

Write-Host "========== TCP =========="

$targets = @(
    @{ Hostname = "100.90.146.57"; Port = 80 },
    @{ Hostname = "100.90.146.57"; Port = 443 },
    @{ Hostname = "100.96.19.7"; Port = 25565 },
    @{ Hostname = "100.101.10.36"; Port = 8096 },
    @{ Hostname = "100.96.19.7"; Port = 8080 }
)

foreach ($target in $targets) {
    Test-NetConnection -ComputerName $target.Hostname `
        -Port $target.Port -WarningAction SilentlyContinue |
        Select-Object ComputerName, RemotePort, TcpTestSucceeded
}
