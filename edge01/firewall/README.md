# Firewall edge01

Verificatiedatum: 11 december 2026.

## Actieve firewall

Backend: iptables-nft.

| Chain | IPv4-policy | IPv6-policy |
|---|---|---|
| INPUT | ACCEPT | ACCEPT |
| FORWARD | DROP | ACCEPT |
| OUTPUT | ACCEPT | ACCEPT |

## Docker

DOCKER-USER bevat uitsluitend een RETURN-regel.
Docker-netwerkisolatie is aanwezig.

De Traefik-container gebruikt tijdens de audit
het interne Docker-adres 172.18.0.2.

| Hostadres | TCP-poort | Containerdoel |
|---|---|---|
| 10.20.27.141 | 80 | 172.18.0.2:80 |
| 10.20.27.141 | 443 | 172.18.0.2:443 |
| 100.90.146.57 | 80 | 172.18.0.2:80 |
| 100.90.146.57 | 443 | 172.18.0.2:443 |

Het interne containeradres kan wijzigen.

## Tailscale

- Automatisch beheerde ts-input en ts-forward chains.
- UDP 41641 toegestaan.
- Verkeer via tailscale0 wordt verwerkt door Tailscale.
- IPv4 CGNAT anti-spoofingregels aanwezig.
- Identiteitsgebonden toegangsbeleid via Tailscale-grants.

## Aandachtspunten

- Geen afzonderlijke restrictieve INPUT-policy aangetroffen.
- IPv6 FORWARD-policy staat op ACCEPT.
- Campus- en gastnetwerkisolatie moeten worden getest.
- De Proxmox-firewallregels zijn nog niet volledig geverifieerd.

## Broncommando's

    sudo iptables-save
    sudo ip6tables-save
    sudo nft list ruleset

Deze documentatie beschrijft de actieve configuratie.
Automatisch gegenereerde Docker- en Tailscale-regels
worden niet als statisch herstelscript gepubliceerd.

Tijdens deze audit werden geen firewallregels gewijzigd.
