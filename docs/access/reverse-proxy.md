# Reverse proxy en webtoegang

Verificatiedatum: 11 december 2026.

## Traefik

Traefik draait op edge01.

Installatiemap: /opt/pixelpeak/traefik

Luisteradressen:

- 10.20.27.141:80
- 10.20.27.141:443
- 100.90.146.57:80
- 100.90.146.57:443

De Docker-image is vastgelegd met een SHA256-digest.

## Routes

| Hostnaam | Backend | Authenticatie |
|---|---|---|
| auth.pixelpeak.test | 10.20.27.142:9000 | Authentik |
| admin.pixelpeak.test | 10.20.27.142:8081 | Forward Auth |
| join.pixelpeak.test | 10.20.27.142:8082 | Openbare registratiepagina |
| map.pixelpeak.test | 10.20.27.143:8080 | Forward Auth |
| jellyfin.pixelpeak.test | 10.20.27.142:8096 | OIDC via Authentik |

De registratiepagina is toegankelijk zonder applicatielogin.
Registratie zelf vereist een geldige uitnodiging.

## Forward Auth

Adminapp gebruikt de Authentik-outpost op media01
via het Tailscale-adres 100.101.10.36:9000.

De wereldkaart gebruikt de Authentik Forward Auth-middleware
en een afzonderlijke outpost-route.

## Beveiliging

- Docker exposedByDefault is uitgeschakeld.
- De Traefik-dashboardoptie insecure is uitgeschakeld.
- De Docker-socket is read-only gemount.
- Dynamische configuratiebestanden worden read-only gemount.
- Backendfirewalls beperken rechtstreekse toegang.
- Private certificaatsleutels worden niet gepubliceerd.

## TLS

De TLS-configuratie verwijst naar lokale certificaatbestanden.

HTTP-naar-HTTPS-redirects zijn geconfigureerd voor
Auth en Join.

De verzamelde Jellyfin-router gebruikt de HTTP-entrypoint.
Volledige HTTPS-dekking is daarom niet bevestigd.

De browservertrouwensketen van de lokale CA moet nog
functioneel worden gecontroleerd.

## Verificatie

De actieve Traefik-configuratiebestanden zijn verzameld.
Volledige routing-, TLS-, header-spoofing- en fail-closed
acceptatietesten staan nog open.

Relevante testen: PRX-01, PRX-02, PRX-03, IAM-02,
MAP-03, WEB-02 en FAIL-01.

## Configuratiebestanden

Zie edge01/traefik/ voor de verzamelde Compose-configuratie,
statische configuratie en dynamische routers.
