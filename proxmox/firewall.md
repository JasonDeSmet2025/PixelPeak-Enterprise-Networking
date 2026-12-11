# Proxmox firewall

Verificatiedatum: 11 december 2026.

## Huidige configuratie

Node: EnterpriseNetworking.

| Onderdeel | Status |
|---|---|
| pve-firewall status | disabled/running |
| pve-firewall service | active |
| proxmox-firewall service | active |
| Datacenterregels | Geen aangetroffen |
| Noderegels | Geen aangetroffen |
| VM 101 firewallregels | Geen aangetroffen |
| VM 102 firewallregels | Geen aangetroffen |
| VM 103 firewallregels | Geen aangetroffen |

Alle drie de VM-netwerkinterfaces hebben firewall=1.
Dit betekent niet dat de firewall effectief actief is.

## Beveiligingslagen

- Lokale iptables-regels op de VM's.
- Docker DOCKER-USER-regels.
- Tailscale-grants.
- Traefik reverse proxy.
- Authentik-toegangscontrole.
- Minecraft-whitelist.

## Restrisico

De klassieke Proxmox-firewall is uitgeschakeld.
Er zijn geen specifieke Proxmox-firewallregels aangetroffen.

Hierdoor is geen aanvullende filtering op
hypervisorniveau aangetoond.

De effectieve netwerkisolatie moet worden gevalideerd
met positieve en negatieve toegangstesten.

## Aanbeveling

Onderzoek aanvullende filtering op Proxmox-niveau.
Behoud hierbij de vereiste managementtoegang,
campustoegang en Tailscale-connectiviteit.

Tijdens de audit zijn geen wijzigingen uitgevoerd.

## Verificatiecommando's

- pve-firewall status
- pvesh get /cluster/firewall/options
- pvesh get /cluster/firewall/rules
- pvesh get /nodes/EnterpriseNetworking/firewall/options
- pvesh get /nodes/EnterpriseNetworking/firewall/rules
- VM-specifieke firewallopties en regels via pvesh.
