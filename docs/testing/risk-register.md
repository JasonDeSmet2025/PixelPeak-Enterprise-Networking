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
| R-08 | Onvoldoende Docker-segmentatie | Laag | Hoog | Laag |
| R-09 | Ongewenste Minecraft-netwerktoegang | Laag | Hoog | Middel |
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
| R-05 | Centrale authenticatie en fail-closed proxybeleid | Herstelprocedure periodiek herhalen |
| R-06 | Persistente Docker-opslag | Backup- en herstelprocedure valideren |
| R-07 | VM-budget en containerlimieten | Resourcegebruik monitoren |
| R-08 | Afzonderlijk intern databasenetwerk | Isolatie periodiek controleren |
| R-09 | Specifieke IPv4-bindings, firewall en whitelist | Positieve en negatieve toegangstesten |
| R-10 | Lokale certificaten en expliciete CA-vertrouwensketen | Revocatiecontrole en trust op clients beoordelen |
| R-11 | Authentik-groepsbindings en Jellyfin Group Mapping | IAM-05 resterend deel en wijzigingen opnieuw testen |
| R-12 | Handmatige offboardingprocedure | Intrekking van alle rechten testen |
| R-13 | TOTP-validatie | Tokenvaliditeit en sessiebeleid beoordelen |

## Openstaande beveiligingsbevindingen

### R-08 - Docker-netwerksegmentatie

Op 11 december 2026 opgelost.

Media01 gebruikt drie afzonderlijke Docker-netwerken:
pixelpeak-app, pixelpeak-identity en pixelpeak-db.

Het databasenetwerk is intern. PostgreSQL heeft geen
gepubliceerde hostpoort.

Verbinding vanuit Authentik naar PostgreSQL werd bevestigd.
Directe databaseverbinding vanuit Adminapp werd geblokkeerd.

De Docker-socket van de Authentik-worker blijft een aandachtspunt.

### R-09 - Minecraft-poortbinding

Op 11 december 2026 is de wildcard-binding verwijderd.

Minecraft luistert uitsluitend op 10.20.27.143:25565
en 100.96.19.7:25565.

De bestaande firewallregels zijn behouden.
TCP-toegang via Tailscale werd bevestigd.
RCON is uitgeschakeld.

Campusgebonden tests en toegangstesten met afzonderlijke
gebruikersidentiteiten moeten nog worden afgerond.


### R-10 - TLS

Tijdens de controle werd een browserwaarschuwing
over de beveiliging van de Authentik-verbinding waargenomen.

De actieve routes gebruiken de lokale PixelPeak-CA. Het publieke CA-certificaat
staat in de repository; private sleutels niet. De acceptatietesten gebruikten
`--ssl-no-revoke`, waardoor revocatiecontrole nog niet is bewezen.

### R-11 - Jellyfin-autorisatie

De ontbrekende groepsbinding werd op 11 december gecorrigeerd. JEL-01 en JEL-02
zijn functioneel gevalideerd. IAM-05 blijft BLOCKED voor het ontbrekende
Minecraft/VPN-deel; IAM-06 blijft BLOCKED voor approval/offboarding.

Zie docs/operations/incident-report.md.

## Risicobeheer

De projectbeheerder is verantwoordelijk voor opvolging
van de technische risico's.

Risico's worden opnieuw beoordeeld na configuratiewijzigingen
en na uitvoering van de acceptatietesten.

De restrisico's worden niet als formeel geaccepteerd beschouwd
zolang de eindvalidatie niet is afgerond.
