# MinedMap

## Deployment

- VM: game01
- Hostname: map.pixelpeak.test
- Backend: 10.20.27.143:8080
- Renderer: MinedMap
- Viewer: MinedMap Viewer
- Afbeeldingsformaat: WebP

## Architectuur

De renderer leest de Minecraft-wereld via een
read-only volume en genereert kaartbestanden.

De renderer heeft network_mode: none.

De viewer leest de gegenereerde kaartbestanden
via een read-only volume.

Beide containerimages zijn vastgezet met SHA256-digests.

## Beveiliging

- Backendpoort 8080 uitsluitend toegankelijk
  voor edge01 via de IPv4 DOCKER-USER-regels.
- Traefik verzorgt de reverse proxy.
- Authentik verzorgt forward authentication.
- Vereiste groep: pp-map-viewers.

## Configuratie

- Docker Compose: ../compose.yml
- Firewall: ../firewall/
- Traefik: ../../edge01/traefik/dynamic/map.yml

Wereldgegevens en gegenereerde kaartbestanden
worden niet opgenomen in Git.

## Acceptatietesten

- MAP-01: toegelaten mapviewer.
- MAP-02: gebruiker zonder mapgroep.
- MAP-03: directe backendtoegang en headercontrole.

Volledige functionele validatie staat nog open.
