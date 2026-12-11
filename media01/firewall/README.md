# Firewall media01

Verificatiedatum: 11 december 2026.

## Actieve firewall

Backend: iptables-nft.

| Chain | IPv4-policy | IPv6-policy |
|---|---|---|
| INPUT | ACCEPT | ACCEPT |
| FORWARD | DROP | ACCEPT |
| OUTPUT | ACCEPT | ACCEPT |

## Backendbeveiliging

| Dienst | Hostpoort | Toegelaten bron |
|---|---|---|
| Jellyfin | TCP 8096 | edge01 |
| Adminapp | TCP 8081 | edge01 |
| Enrollment | TCP 8082 | edge01 |

Edge01 heeft LAN-adres 10.20.27.141.
Media01 heeft LAN-adres 10.20.27.142.

DOCKER-USER bevat negen specifieke IPv4-regels.
Bestaande verbindingen worden toegestaan.
Nieuwe doorgestuurde verbindingen naar deze poorten
worden alleen vanaf edge01 toegestaan.
Overige bronnen worden geblokkeerd.

## Authentik en PostgreSQL

Authentik publiceert TCP 9000 en 9443 uitsluitend
op het Tailscale-adres 100.101.10.36.

Toegang wordt beperkt via het Tailscale-beleid.
PostgreSQL heeft geen gepubliceerde hostpoort.

## Persistente configuratie

| Bestand | Installatiepad |
|---|---|
| pixelpeak-jellyfin-firewall.sh | /usr/local/sbin/ |
| pixelpeak-jellyfin-firewall.service | /etc/systemd/system/ |

De systemd-service is enabled en active.
De service wordt uitgevoerd na Docker.

Het script controleert bestaande regels voordat
nieuwe regels worden toegevoegd.

De negen actieve regels komen overeen met het script.

## Aandachtspunten

- IPv6 DOCKER-USER bevat geen specifieke regels.
- Geen IPv6 Docker-portforwarding aangetroffen.
- De INPUT-policy staat op ACCEPT.
- Docker-netwerksegmentatie is gerealiseerd via compose.override.yml.
- Werking na een herstart is nog niet getest.
- Volledige negatieve toegangstesten staan nog open.

## Relevante acceptatietesten

PRX-02, PRX-03, WEB-02, IAM-02 en SEC-01.

Tijdens deze audit zijn geen actieve firewallregels gewijzigd.
