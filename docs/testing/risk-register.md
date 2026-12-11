# PixelPeak Studios - Risk Register

Datum: 11 december 2026.

## Risicobeoordeling

Kans en impact worden beoordeeld als Laag, Middel of Hoog.
De beoordelingen zijn kwalitatieve inschattingen.

| ID | Risico | Kans | Impact | Restrisico |
|---|---|---|---|---|---|
| R-01 | Directe toegang tot backends | Middel | Hoog | Middel |
| R-02 | Secrets in GitHub | Laag | Hoog | Laag |
| R-03 | Te ruime Tailscale-rechten | Laag | Hoog | Middel |
| R-04 | Identity header spoofing | Middel | Hoog | Middel |
| R-05 | Authentik-uitval | Middel | Hoog | Middel |
| R-06 | Verlies van persistente data | Middel | Hoog | Hoog |
| R-07 | Resource-uitputting | Middel | Middel | Middel |
| R-08 | Onvoldoende Docker-segmentatie | Middel | Hoog | Hoog |
| R-09 | Minecraft wildcard-poortbinding | Middel | Hoog | Middel |
| R-10 | Onvoldoende TLS-vertrouwen | Middel | Hoog | Middel |
| R-11 | Onjuiste groepsautorisatie | Middel | Hoog | Middel |
| R-12 | Onvolledige offboarding | Middel | Hoog | Middel |
| R-13 | Lange geldigheid Adminapp-token | Middel | Hoog | Middel |

## Maatregelen en opvolging

| ID | Bestaande maatregel | Verdere actie |
|---|---|---|
| R-01 | Backendfirewalls en Traefik | Negatieve toegangstesten |
| R-02 | Gitignore en gesaniteerde configuraties | Secretcontrole voor iedere push |
| R-03 | Gerichte Tailscale-grants | Testen met afzonderlijke identiteiten |
| R-04 | Forward Auth en backendbeperking | Header-spoofingtest |
| R-05 | Centrale authenticatie | Fail-closed gedrag testen |
| R-06 | Persistente Docker-opslag | Backup- en herstelprocedure valideren |
| R-07 | VM-budget en containerlimieten | Resourcegebruik monitoren |
| R-08 | Databasepoort niet gepubliceerd | Docker-netwerken segmenteren |
| R-09 | Tailscale-beleid en whitelist | Specifieke IPv4-bindings toepassen |
| R-10 | Lokale certificaten | Vertrouwensketen en HTTPS controleren |
| R-11 | Authentik-groepsbindings | Positieve en negatieve toegangstesten |
| R-12 | Handmatige offboardingprocedure | Intrekking van alle rechten testen |
| R-13 | TOTP-validatie | Tokenvaliditeit en sessiebeleid beoordelen |

## Openstaande beveiligingsbevindingen

### R-08 - Docker-netwerksegmentatie

Media01 gebruikt volgens de verzamelde configuratie
een gedeeld standaardnetwerk.

De gewenste scheiding tussen applicaties, identiteit
en database is nog niet gerealiseerd.

Zie docs/network/sec01-netwerk-migratieplan.md.

### R-09 - Minecraft-poortbinding

Minecraft gebruikt volgens de verzamelde Compose-configuratie
een wildcard-binding voor TCP 25565.

De voorgestelde specifieke LAN- en Tailscale-bindings
zijn nog niet bevestigd als uitgevoerd.

Zie docs/network/sec02-minecraft-binding-ipv6-plan.md.

### R-10 - TLS

Tijdens de controle werd een browserwaarschuwing
over de beveiliging van de Authentik-verbinding waargenomen.

De exacte oorzaak en certificaatvertrouwensketen
moeten nog verder worden onderzocht.

### R-11 - Jellyfin-autorisatie

De ontbrekende groepsbinding werd op 11 december gecorrigeerd.
Functionele validatie staat nog open.

Zie docs/operations/incident-report.md.

## Risicobeheer

De projectbeheerder is verantwoordelijk voor opvolging
van de technische risico's.

Risico's worden opnieuw beoordeeld na configuratiewijzigingen
en na uitvoering van de acceptatietesten.

De restrisico's worden niet als formeel geaccepteerd beschouwd
zolang de eindvalidatie niet is afgerond.
