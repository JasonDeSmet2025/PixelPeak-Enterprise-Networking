# Firewall game01

Verificatiedatum: 11 december 2026.

## Actieve firewall

Backend: iptables-nft.

| Chain | IPv4-policy | IPv6-policy |
|---|---|---|
| INPUT | ACCEPT | ACCEPT |
| FORWARD | DROP | ACCEPT |
| OUTPUT | ACCEPT | ACCEPT |

## MinedMap

De mapviewer wordt gepubliceerd op 10.20.27.143:8080.

| Bron | Beleid |
|---|---|
| Edge01 (10.20.27.141) | ACCEPT |
| Bestaande verbindingen | ACCEPT |
| Overige doorgestuurde IPv4-verbindingen | DROP |

## Minecraft

Minecraft gebruikt TCP 25565.

| Bron | Beleid |
|---|---|
| Campusnetwerk 10.20.0.0/16 naar 10.20.27.143 | ACCEPT |
| tailscale0 naar 100.96.19.7 | ACCEPT |
| Bestaande verbindingen | ACCEPT |
| Overige doorgestuurde IPv4-verbindingen | DROP |

Aanvullende toegangscontrole:

- Tailscale-grant voor de playtestergroep.
- Minecraft online-mode.
- Minecraft-whitelist.
- RCON uitgeschakeld.

## Persistente configuratie

| Bestand | Installatiepad |
|---|---|
| pixelpeak-map-firewall.sh | /usr/local/sbin/ |
| pixelpeak-map-firewall.service | /etc/systemd/system/ |

De systemd-service is enabled en active.
De service wordt uitgevoerd na Docker.

Het script bevat zeven projectgebonden IPv4-regels.
Deze komen overeen met de actieve firewallregels.

Het script verwijdert ook verouderde Minecraft-regels
en controleert of nieuwe regels al aanwezig zijn.

## Openstaande beveiligingspunten

- Minecraft gebruikt specifieke LAN- en Tailscale-poortbindings.
- IPv6 DOCKER-USER bestaat niet.
- IPv6 INPUT en FORWARD staan op ACCEPT.
- Volledige IPv6-afscherming is niet bewezen.
- Werking na een herstart is nog niet getest.
- Functionele acceptatietesten moeten worden afgerond.

## Relevante acceptatietesten

VPN-02, VPN-03, MAP-01, MAP-02, MAP-03,
MC-01 en MC-02.

Tijdens deze audit zijn geen actieve firewallregels gewijzigd.
