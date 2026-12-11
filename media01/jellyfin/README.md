# Jellyfin

## Deployment

- VM: media01
- Backend: 10.20.27.142:8096
- Hostname: jellyfin.pixelpeak.test
- SSO-plugin: 1.12.26.0
- Identity provider: Authentik
- OIDC-issuer: https://auth.pixelpeak.test
- Toegangsgroep: pp-media-users

## Beveiliging

De backendpoort is via DOCKER-USER beperkt tot edge01.
De Docker-image is vastgezet met een SHA256-digest.
Authentik verzorgt de SSO-authenticatie.

Op 11 december 2026 werd de ontbrekende
pp-media-users-policybinding toegevoegd. De Jellyfin OIDC Group Mapping deelt
`PixelPeak Movies` met `pp-media-users`, zonder adminrechten. De mapping wordt
bij iedere login declaratief toegepast.

De permanente Jellyfin-startupconfiguratie voert vóór de serverstart
`update-ca-certificates` uit en start daarna `/jellyfin/jellyfin`. Hierdoor kan
Jellyfin de lokale Authentik-CA vertrouwen voor OIDC-discovery.

Zie ../../docs/operations/incident-report.md.

## Configuratie

- Docker Compose: ../compose.yml
- Firewall: ../firewall/
- Reverse proxy: ../../edge01/traefik/dynamic/jellyfin.yml

Mediabestanden, databases, tokens en runtimeconfiguratie
worden niet gepubliceerd.

## Actuele acceptatiestatus

- JEL-01: PASS — OIDC-login, Group Mapping en playback bevestigd.
- JEL-02: PASS — gebruiker zonder mediagroep geweigerd.
- PRX-02: PASS — directe backendtoegang geweigerd.
- De overige actuele statussen staan in [acceptance-tests.md](../../docs/testing/acceptance-tests.md).

De verzamelde Traefik-configuratie en lokale CA-keten worden beschreven in
[reverse-proxy.md](../../docs/access/reverse-proxy.md).
