# Minecraft

## Deployment

- VM: game01
- LAN-adres: 10.20.27.143
- Tailscale-adres: 100.96.19.7
- Hostname: mc.pixelpeak.test
- TCP-poort: 25565
- Server: Vanilla
- Versie: 26.1
- Maximum spelers: 5
- Java-geheugen: 2 GB
- Containergeheugenlimiet: 2500 MB
- CPU-limiet: 1.5
- View distance: 6
- Simulation distance: 4

## Beveiliging

- Online-mode ingeschakeld.
- Whitelist ingeschakeld en afgedwongen.
- RCON uitgeschakeld.
- Tailscale-grant voor goedgekeurde playtesters.
- IPv4-firewall beperkt toegang tot campus en Tailscale.

## Configuratie

- Docker Compose: ../compose.yml
- Firewall: ../firewall/

De Minecraft-wereld, whitelist, operatorgegevens
en runtimebestanden worden niet gepubliceerd.

## Openstaande controles

Minecraft publiceert TCP 25565 uitsluitend op 10.20.27.143 en 100.96.19.7.
Expliciete IPv4-bindings en IPv6-afscherming
moeten nog worden afgewerkt.

Acceptatietesten: VPN-02, VPN-03, MC-01 en MC-02.
