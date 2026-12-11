# IP-plan

Verificatiedatum: 11 december 2026.

## Netwerken

| Netwerk | Gebruik |
|---|---|
| 10.20.0.0/16 | Campusnetwerk |
| 10.20.27.0/24 | Gereserveerd VM-subnet |
| 100.64.0.0/10 | Tailscale CGNAT-adresbereik |

## IP-adressen

| Systeem | LAN IPv4 | Tailscale IPv4 |
|---|---|---|
| Proxmox | 10.20.27.12 | Niet gedocumenteerd |
| edge01 | 10.20.27.141 | 100.90.146.57 |
| media01 | 10.20.27.142 | 100.101.10.36 |
| game01 | 10.20.27.143 | 100.96.19.7 |

## Split DNS

| Hostnaam | Campus IPv4 | Tailscale IPv4 |
|---|---|---|
| auth.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| admin.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| join.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| map.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| jellyfin.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| mc.pixelpeak.test | 10.20.27.143 | 100.96.19.7 |

## DNS-servers

- Campus: 10.20.27.141
- Tailscale: 100.90.146.57
- Upstream DNS: 10.20.0.1
- Interne DNS-zone: pixelpeak.test

## Verificatie

De zes DNS-records zijn via Tailscale gecontroleerd.
De campusconfiguratie is gecontroleerd in dnsmasq.
Een functionele DNS-test vanaf een campusclient staat nog open.

Tailscale-adressen zijn geen publieke internetadressen.

## Gerelateerde bestanden

- edge01/dns/pixelpeak.conf
- edge01/dns/dnsmasq-tailscale.conf
- proxmox/network-plan.md
