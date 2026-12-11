# Bewijs- en screenshotchecklist

Uitvoerder: Jason De Smet.

## Proxmox en netwerkbeveiliging

- [ ] PVE-01 - Proxmox VM-overzicht met CPU, RAM en disk.
- [ ] SEC-01 - Guest kan interne en managementzones niet bereiken.
- [ ] SEC-02 - Staff of playtester kan beheerinterfaces niet bereiken.
- [ ] MGT-01 - SSH-bereikbaarheid naar alle VM's is vastgelegd in [MGT-01-01-ssh-connectivity.txt](MGT-01-01-ssh-connectivity.txt); IT-rolbewijs nog nodig.

## Tailscale en DNS

- [ ] VPN-01 - Media-user bereikt Jellyfin via Tailscale en Authentik.
- [ ] VPN-02 - Playtester bereikt game01 op TCP 25565.
- [ ] VPN-03 - Media-only gebruiker bereikt Minecraft niet.
- [ ] VPN-04 - Playtester bereikt proxy, maar Jellyfin en ongeautoriseerde SSH worden geweigerd.
- [x] DNS-01 - DNS-resolutie van Jellyfin, map en Minecraft via Tailscale: [DNS-01-01-resolution.txt](DNS-01-01-resolution.txt). Campuszijde nog niet getest.

## Reverse proxy en backendisolatie

- [x] PRX-01 - Alle vijf webdiensten bereikbaar via Traefik volgens hun toegangsbeleid: [PRX-01-01-routes.txt](PRX-01-01-routes.txt).
- [x] PRX-02 - Directe toegang tot Jellyfin-poort 8096 geweigerd: [PRX-02-01-direct-jellyfin-denied.txt](PRX-02-01-direct-jellyfin-denied.txt).
- [x] PRX-03 - Database, uitnodigingsbackend, kaartbackend en dashboard afgeschermd voor de externe testclient: [PRX-03-01-backends-denied.txt](PRX-03-01-backends-denied.txt).
- [ ] WEB-01 - Uitnodigingspagina zonder login via campus en Tailscale.
- [x] WEB-02 - Uitnodigingsbackend alleen bereikbaar vanaf edge01: [WEB-02-01-source-segmentation.txt](WEB-02-01-source-segmentation.txt).

## Jellyfin

- [ ] JEL-01 - OIDC-login en library-ACL zijn bewezen, maar `test-media` ziet 0 library-items; scan/pathcontrole en playback blijven open. Bewijs: [JEL-01-02-policy-persistent.png](JEL-01-02-policy-persistent.png) en [JEL-01-03-test-media-library-zero-items.png](JEL-01-03-test-media-library-zero-items.png).
- [ ] JEL-02 - Playtester zonder mediagroep wordt geweigerd.

## Authentik

- [x] IAM-01 - Adminapp vereist IT-groep en TOTP. Live groepstoegang en TOTP bevestigd; eindbewijs: [IAM-01-01-admin-authorized.png](IAM-01-01-admin-authorized.png).
- [x] IAM-02 - Zelf aangeleverde identity-header omzeilt forward auth niet: [IAM-02-01-header-spoof-denied.txt](IAM-02-01-header-spoof-denied.txt).
- [ ] IAM-03 - Geldige tijdsgebonden uitnodiging maakt pending account.
- [ ] IAM-04 - Ongeldige, verlopen en hergebruikte uitnodiging geweigerd.
- [ ] IAM-05 - Pending account krijgt geen servicerechten.
- [ ] IAM-06 - Goedkeuring en offboarding wijzigen groeps-, VPN- en whitelistrechten correct.

## Wereldkaart

- [ ] MAP-01 - Mapviewer ziet gegenereerde Minecraft-kaart.
- [x] MAP-02 - Gebruiker zonder mapgroep wordt geweigerd: [MAP-02-01-admin-denied.png](MAP-02-01-admin-denied.png).
- [x] MAP-03 - Directe backendtoegang en headerspoofing worden geweigerd: [MAP-03-01-backend-spoof-denied.txt](MAP-03-01-backend-spoof-denied.txt).

## Uitvalscenario

- [ ] FAIL-01 - Beschermde diensten reageren veilig bij IdP/outpost-uitval.
- [ ] FAIL-01 - Publieke uitnodigingspagina blijft bereikbaar tijdens uitval.

Voer de uitvaltest alleen uit tijdens een gepland
testmoment met een herstelprocedure.

## Minecraft

- [ ] MC-01 - Gewhiteliste playtester kan daadwerkelijk joinen.
- [ ] MC-02 - Niet-toegelaten externe gebruiker wordt geweigerd.
- [x] MC-02 - RCON is niet bereikbaar: [MC-02-01-rcon-denied.txt](MC-02-01-rcon-denied.txt). De ongeautoriseerde identiteitstest blijft open.

## Aanvullend architectuurbewijs

- [ ] Tailscale-overzicht met drie afzonderlijke nodes.
- [ ] Tailscale-grants en tags.
- [ ] Docker-containerstatus per VM.
- [ ] Actieve firewallregels per VM.
- [ ] Authentik-applicaties en groepsbindingen.
- [ ] Enrollment-flow en pending-groep.
- [ ] Minecraft-wereld blijft behouden na herstart.
- [ ] Tailscale direct/DERP-pad en latency.
- [ ] Jellyfin direct play zonder zware transcoding.

## Bestandsnamen

Gebruik bijvoorbeeld:

PVE-01-01-resources.png
VPN-02-01-connectivity.png
JEL-01-01-login.png
JEL-01-02-playback.png
IAM-01-01-mfa-required.png
MC-01-01-game-joined.png

## Testcontext

Noteer per test:

- Datum en uitvoerder.
- Gebruikte identiteit en netwerk.
- Concrete testactie.
- Verwacht en werkelijk resultaat.
- PASS, FAIL of BLOCKED.
- Bestandsnaam van het bewijs.
- Issue bij afwijkingen.

Werk ook ../acceptance-tests.md bij.

## Privacy

Verwijder wachtwoorden, tokens, cookies,
uitnodigingslinks, TOTP-codes, QR-codes,
private keys en publieke IP-adressen uit bewijs.

Gebruik uitsluitend testaccounts en legale testmedia.

Een screenshot zonder testcontext is onvoldoende.

Er worden geen fictieve testresultaten toegevoegd.

De live screenshot [IAM-01-01-admin-authorized.png](IAM-01-01-admin-authorized.png) toont uitsluitend de geredigeerde testidentiteit `test-admin`, naam, groep `pp-it-admins` en de beveiligde adminpagina. Jason bevestigde aanvullend dat TOTP tijdens dezelfde login werd gevraagd en ingevuld; de TOTP-code en loginvelden zijn niet opgenomen.
