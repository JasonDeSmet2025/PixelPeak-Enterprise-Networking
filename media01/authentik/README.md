# Authentik

## Deployment

- VM: media01
- Versie: 2026.8.5
- URL: https://auth.pixelpeak.test
- Tailscale-adres: 100.101.10.36
- Hostpoorten: TCP 9000 en 9443
- Database: PostgreSQL 16

## Applications

| Application | Provider |
|---|---|
| PixelPeak Adminapp | Proxy Provider |
| PixelPeak Jellyfin | OAuth2/OpenID |
| PixelPeak Map | Proxy Provider |

## Toegangscontrole

| Groep | Functie |
|---|---|
| pp-it-admins | Adminapp met TOTP |
| pp-media-users | Jellyfin |
| pp-map-viewers | Wereldkaart |
| pp-playtesters | Goedgekeurde spelers |
| pp-pending-players | Wacht op goedkeuring |

De enrollment-flow vereist een uitnodiging.
Nieuwe gebruikers worden als inactieve externe
gebruikers aangemaakt in pp-pending-players.

## Configuratie

Zie ../compose.yml voor de Docker-deployment.

Aanvullende documentatie:

- ../../docs/access/identity-access-matrix.md
- ../../docs/access/enrollment-lifecycle.md
- ../../docs/access/reverse-proxy.md

Secrets, tokens, uitnodigingen en databasegegevens
worden niet opgenomen in Git.

Een volledige Authentik-blueprint is niet geëxporteerd.
Functionele toegangs- en MFA-tests staan nog open.
