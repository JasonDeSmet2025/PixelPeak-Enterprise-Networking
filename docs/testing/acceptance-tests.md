# Acceptatietesten PixelPeak Studios

Bron: Enterprise Networking, hoofdstuk 11, sectie 7.
Uitvoerder: Jason De Smet.
Testdatum: 11 december 2026.

## Definitieve testmatrix

De matrix is de actuele statusbron. `BLOCKED` betekent dat een deel van het
officiële scenario niet volledig is bewezen; een BLOCKED-test wordt niet als
PASS voorgesteld.

| ID | Verwacht resultaat | Actuele observatie | Status | Bewijs |
|---|---|---|---|---|
| PVE-01 | Binnen CPU-, RAM- en diskbudget | 5 vCPU, 7,5 GiB RAM en 50 GiB disk; hostvrije opslag niet vastgesteld. | BLOCKED | [resources](evidence/proxmox-netwerkbeveiliging/PVE-01-01-resources.png) |
| SEC-01 | Guest bereikt interne/managementzones niet | Negatieve gasttesten uitgevoerd; volledige zonetest ontbreekt. | BLOCKED | [guest-denied](evidence/proxmox-netwerkbeveiliging/SEC-01-01-external-guest-denied.png), [segmentatie](evidence/proxmox-netwerkbeveiliging/SEC-01-02-netbird-segmentation.png) |
| SEC-02 | Staff/playtester bereikt beheerinterface niet | Playtester geweigerd; volledige managementisolatie niet bewezen. | BLOCKED | [admin-denied](evidence/proxmox-netwerkbeveiliging/SEC-02-01-playtester-admin-denied.png) |
| MGT-01 | IT-beheerder bereikt alle VM's via SSH | SSH met sleutel naar drie VM's bevestigd. | PASS | [connectiviteit](evidence/MGT-01-01-ssh-connectivity.txt), [admin access](evidence/proxmox-netwerkbeveiliging/MGT-01-02-ssh-admin-access.png) |
| VPN-01 | Media-user bereikt Jellyfin via Tailscale en Authentik | `test-media` bereikt Jellyfin via Tailscale en SSO. | PASS | [SSO access](evidence/tailscale-dns/VPN-01-01-jellyfin-sso-access.png) |
| VPN-02 | Playtester bereikt game01:25565 | TCP 25565 bereikbaar en Minecraft-join bevestigd. | PASS | [connectiviteit](evidence/tailscale-dns/VPN-02-01-minecraft-connectivity.png) |
| VPN-03 | Media-only gebruiker bereikt Minecraft niet | Geen afzonderlijke media-only Tailscale-identiteit beschikbaar. | BLOCKED | Geen |
| VPN-04 | Proxy bereikbaar; Jellyfin en ongeautoriseerde SSH geweigerd | Deeltesten geslaagd; afzonderlijke VPN-roltest ontbreekt. | BLOCKED | [SSH scope](evidence/VPN-04-01-ssh-scope.txt), [zonder sleutel](evidence/tailscale-dns/VPN-04-02-ssh-without-key-denied.png) |
| DNS-01 | Split DNS voor Jellyfin, kaart en Minecraft | Zes hostnames resolveerden via LAN en Tailscale. | PASS | [tekstbewijs](evidence/DNS-01-01-resolution.txt), [Tailscale](evidence/tailscale-dns/DNS-01-02-tailscale-resolution.png), [LAN](evidence/tailscale-dns/DNS-01-03-lan-resolution.png) |
| PRX-01 | Traefik routeert vijf webdiensten correct | HTTPS-routes geven verwachte statussen via LAN en Tailscale. | PASS | [tekstbewijs](evidence/PRX-01-01-routes.txt), [HTTPS](evidence/reverse-proxy-backendisolatie/PRX-01-02-https-routes.png), [LAN](evidence/reverse-proxy-backendisolatie/PRX-01-03-lan-https-routes.png) |
| PRX-02 | Jellyfin-backend 8096 niet rechtstreeks bereikbaar | Directe backendtoegang geweigerd; proxyroute werkt. | PASS | [direct](evidence/PRX-02-01-direct-jellyfin-denied.txt), [backends](evidence/reverse-proxy-backendisolatie/PRX-02-03-tailscale-backends-denied.png) |
| PRX-03 | Database, backends en dashboard afgeschermd | Geteste backendpoorten waren niet bereikbaar. | PASS | [backends](evidence/PRX-03-01-backends-denied.txt) |
| WEB-01 | Invitepagina zonder login lokaal en via VPN | LAN en Tailscale geven HTTP 200. | PASS | [LAN](evidence/WEB-01-01-invite.png), [Tailscale](evidence/reverse-proxy-backendisolatie/WEB-01-02-tailscale-public-invite.png) |
| WEB-02 | Alleen edge01 bereikt invitebackend | Edge bereikt invite; directe toegang vanuit andere bronnen geweigerd. | PASS | [segmentatie](evidence/WEB-02-01-source-segmentation.txt) |
| JEL-01 | OIDC-login en afspelen testbestand | Group Mapping `pp-media-users` deelt PixelPeak Movies; login en afspelen bevestigd. | PASS | [playback](evidence/jellyfin/JEL-01-04-test-media-playback.png), [Group Mapping](evidence/jellyfin/JEL-01-05-group-mapping.png) |
| JEL-02 | Playtester zonder mediagroep wordt geweigerd | Authentik weigert `test-player` toegang tot Jellyfin. | PASS | [denied](evidence/jellyfin/JEL-02-01-playtester-denied.webp.png) |
| IAM-01 | Adminapp vereist IT-groep en TOTP | TOTP-uitdaging en succesvolle login als `test-admin` aangetoond. | PASS | [TOTP](evidence/authentik/IAM-01-02-totp-required.png), [authorized](evidence/authentik/IAM-01-03-admin-mfa-authorized.webp.png), [admin](evidence/IAM-01-01-admin-authorized.png) |
| IAM-02 | Identity-header omzeilt forward auth niet | Vervalste headers zonder sessie geven HTTP 302. | PASS | [tekstbewijs](evidence/IAM-02-01-header-spoof-denied.txt), [screenshot](evidence/authentik/IAM-02-02-header-spoof-denied.png) |
| IAM-03 | Geldige invite maakt pending account | `test-invite-03` werd inactief aangemaakt in `pp-pending-players`. | PASS | [registratie](evidence/authentik/IAM-03-01-registration-success.png), [account](evidence/authentik/IAM-03-02-pending-account.webp.png), [groep](evidence/authentik/IAM-03-03-pending-group.webp.png) |
| IAM-04 | Ongeldige, verlopen en hergebruikte invite wordt geweigerd | Alle drie negatieve invitegevallen geweigerd. | PASS | [hergebruik](evidence/authentik/IAM-04-01-reused-invitation-denied.webp.png), [ongeldig](evidence/authentik/IAM-04-02-invalid-invitation-denied.webp.png), [verlopen](evidence/authentik/IAM-04-03-expired-invitation-denied.webp.png) |
| IAM-05 | Pending account krijgt geen servicerechten | Jellyfin, admin en map geweigerd; Minecraft/VPN-deel ontbreekt. | BLOCKED | [Jellyfin](evidence/authentik/IAM-05-01-pending-jellyfin-denied.webp.png), [admin](evidence/authentik/IAM-05-02-pending-admin-denied.webp.png), [map](evidence/authentik/IAM-05-03-pending-map-denied.webp.png) |
| IAM-06 | Goedkeuring en offboarding wijzigen rechten correct | Volledige approval- en offboardingcyclus niet bewezen. | BLOCKED | Geen |
| MAP-01 | Geautoriseerde mapviewer bereikt kaart | Kaart bereikbaar via Traefik. | PASS | [authorized](evidence/minecraft/MAP-01-authorized-access.png) |
| MAP-02 | Gebruiker zonder mapgroep wordt geweigerd | `test-player` en `test-admin` kregen Permission denied. | PASS | [admin](evidence/MAP-02-01-admin-denied.png), [unauthorized](evidence/minecraft/MAP-02-unauthorized-denied.png) |
| MAP-03 | Directe backend en headerspoofing worden geweigerd | Directe toegang geweigerd; spoof gaf HTTP 302. | PASS | [tekstbewijs](evidence/MAP-03-01-backend-spoof-denied.txt), [screenshot](evidence/minecraft/MAP-03-header-spoofing.png) |
| FAIL-01 | Beschermde diensten falen gesloten; invite blijft bereikbaar | Authentik-uitval en herstel bevestigd; invite bleef bereikbaar. | PASS | [SSO uitval](evidence/fail-case/FAIL-01-jellyfin-sso-unavailable.png), [availability](evidence/fail-case/FAIL-01-service-availability.png), [recovery](evidence/fail-case/FAIL-01-service-recovery.png), [SSO herstel](evidence/fail-case/FAIL-01-sso-recovery.png) |
| MC-01 | Gewhiteliste playtester kan joinen en wereld blijft bestaan | Join, serverlog en persistentie vastgelegd. | PASS | [join](evidence/minecraft/MC-01-01-authorized-player-joined.webp.png), [log](evidence/minecraft/MC-01-02-server-join-log.webp.png), [persistentie](evidence/minecraft/MC-01-world-persistence.png) |
| MC-02 | Niet-toegelaten externe gebruiker geweigerd; RCON gesloten | Whitelist en RCON bevestigd; aparte externe VPN-identiteit ontbreekt. | BLOCKED | [RCON](evidence/MC-02-01-rcon-denied.txt), [RCON screenshot](evidence/minecraft/MC-02-rcon-denied.png), [whitelist](evidence/minecraft/MC-02-whitelist-denied.png), [security](evidence/minecraft/MC-02-whitelist-security.png) |

## Resourceverdeling

De actuele VM-verdeling is **5 vCPU, 7,5 GiB RAM en 50 GiB virtuele disk**:

| VM | vCPU | RAM | Disk |
|---|---:|---:|---:|
| edge01 | 1 | 1 GiB | 10 GiB |
| media01 | 2 | 3 GiB | 28 GiB |
| game01 | 2 | 3,5 GiB | 12 GiB |
| **Totaal** | **5** | **7,5 GiB** | **50 GiB** |

Hostvrije Proxmox-opslag is niet vastgesteld; daarom blijft PVE-01 BLOCKED.
Zie [resourcebudget](../architecture/resource-budget.md) en het
[PVE-bewijs](evidence/proxmox-netwerkbeveiliging/PVE-01-01-resources.png).

## Jellyfin Group Mapping

- Authentik-groep: `pp-media-users`.
- Provider: `PixelPeak Authentik`.
- Library: `PixelPeak Movies`.
- Toegang is ingeschakeld; admin- en beheerrechten zijn niet geselecteerd.
- De mapping wordt declaratief bij iedere login toegepast.

Dit is zichtbaar in [JEL-01-05-group-mapping.png](evidence/jellyfin/JEL-01-05-group-mapping.png); de functionele uitkomst staat in [JEL-01-04-test-media-playback.png](evidence/jellyfin/JEL-01-04-test-media-playback.png).

## Historische observaties

De eerdere JEL-01-observatie met nul library-items en de eerdere PVE-01-status
`PASS` waren tussenstanden van dezelfde testdag. De libraryfout is daarna
opgelost via Group Mapping; PVE-01 blijft BLOCKED omdat hostvrije opslag niet
is bewezen. Deze observaties zijn niet de actuele statusbron.

## Testregels en beperkingen

- PASS geldt uitsluitend voor de beschreven identiteit, client en netwerkbron.
- BLOCKED blijft staan wanneer een officieel deel van het scenario ontbreekt.
- Bewijs bevat geen wachtwoorden, tokens, cookies, uitnodigingslinks,
  TOTP-codes of private keys.
- HTTPS-tests gebruikten `--ssl-no-revoke`; certificaatvalidatie bleef actief,
  maar revocatiecontrole werd overgeslagen.
- Zie [risk-register](risk-register.md), [incidentrapport](../operations/incident-report.md)
  en [evidence-index](evidence/README.md).
