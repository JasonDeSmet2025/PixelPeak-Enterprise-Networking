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
pp-media-users-policybinding toegevoegd.

Zie ../../docs/operations/incident-report.md.

## Configuratie

- Docker Compose: ../compose.yml
- Firewall: ../firewall/
- Reverse proxy: ../../edge01/traefik/dynamic/jellyfin.yml

Mediabestanden, databases, tokens en runtimeconfiguratie
worden niet gepubliceerd.

## Openstaande controles

- JEL-01: toegelaten gebruiker.
- JEL-02: gebruiker zonder mediagroep.
- PRX-02: directe backendtoegang blokkeren.
- HTTPS-route en certificaatvertrouwen verifiëren.

De verzamelde Traefik-configuratie bevat momenteel
een HTTP-router voor Jellyfin.
