# Proxmox netwerkplan

**Verificatiedatum:** 11 december 2026

## Fysieke en virtuele netwerkconfiguratie

| Onderdeel | Configuratie |
|---|---|
| Proxmox-node | EnterpriseNetworking |
| Bridge | vmbr0 |
| Uplink | ens18 |
| Proxmox IP | 10.20.27.12/24 |
| Gateway | 10.20.0.1 |
| Campusnetwerk | 10.20.0.0/16 |
| Projectsubnet | 10.20.27.0/24 |
| STP | Uitgeschakeld |
| Forward delay | 0 |

## Virtuele machines

| VM | VMID | Interface | Model | Bridge | Firewall-vlag |
|---|---:|---|---|---|---|
| edge01 | 101 | net0 | VirtIO | vmbr0 | 1 |
| media01 | 102 | net0 | VirtIO | vmbr0 | 1 |
| game01 | 103 | net0 | VirtIO | vmbr0 | 1 |

## IP-adressen

| VM | LAN | Tailscale |
|---|---|---|
| edge01 | 10.20.27.141 | 100.90.146.57 |
| media01 | 10.20.27.142 | 100.101.10.36 |
| game01 | 10.20.27.143 | 100.96.19.7 |

## Netwerkdiagram

```mermaid
flowchart TD
    Campus["Campusnetwerk 10.20.0.0/16"]
    NIC["ens18"]
    Bridge["vmbr0 - 10.20.27.12/24"]
    Edge["edge01 - 10.20.27.141"]
    Media["media01 - 10.20.27.142"]
    Game["game01 - 10.20.27.143"]
    Campus --- NIC
    NIC --- Bridge
    Bridge --- Edge
    Bridge --- Media
    Bridge --- Game
```

## Ontwerp en verificatie

- Alle drie de VM's gebruiken uitsluitend vmbr0.
- Er zijn geen extra virtuele netwerkkaarten vastgesteld.
- De VM-configuraties bevatten geen expliciete VLAN-tags.
- De firewall-vlag is ingeschakeld op alle drie de netwerkkaarten.
- De firewall-vlag alleen bewijst niet dat alle toegangsregels correct werken.
- MAC-adressen zijn bewust niet opgenomen in deze publieke documentatie.

## Bronnen

- qm config 101
- qm config 102
- qm config 103
- /etc/network/interfaces
