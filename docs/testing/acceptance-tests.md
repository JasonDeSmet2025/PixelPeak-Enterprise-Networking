# Acceptatietesten PixelPeak Studios

Bron: Enterprise Networking, hoofdstuk 11, sectie 7.
Uitvoerder: Jason De Smet.
Inventarisatiedatum: 11 december 2026.

## Centrale testmatrix

| ID | Type | Verwacht resultaat | Huidige observatie | Status |
|---|---|---|---|---|
| PVE-01 | Resource | Binnen CPU-, RAM- en diskbudget | Toegewezen VM-resources zijn gedocumenteerd; verse Proxmox-hostopslag en belastingsstabiliteit zijn in deze sessie nog niet gecontroleerd | BLOCKED |
| SEC-01 | Negatief | Guest bereikt geen interne of managementzone | Volledige zonetest ontbreekt | NOT TESTED |
| SEC-02 | Negatief | Staff of playtester bereikt geen beheerinterface | Groepsbeleid aanwezig | NOT TESTED |
| MGT-01 | Positief | IT-beheerder bereikt VM via SSH | SSH naar drie VM's gelukt; roltest nog nodig | NOT TESTED |
| VPN-01 | Positief | Media-user bereikt Jellyfin via Tailscale en Authentik | Volledige gebruikerstest ontbreekt | NOT TESTED |
| VPN-02 | Positief | Playtester bereikt game01 TCP 25565 | TCP-verbinding via Tailscale gelukt; rolcontext nog vastleggen | NOT TESTED |
| VPN-03 | Negatief | Media-only gebruiker bereikt Minecraft niet | Afzonderlijke VPN-identiteit nodig | NOT TESTED |
| VPN-04 | Gelaagd | Proxy bereikbaar, Jellyfin en ongeautoriseerde SSH geweigerd | Volledige roltest ontbreekt | NOT TESTED |
| DNS-01 | Positief | Correcte Split DNS voor Jellyfin, kaart en Minecraft | Alle zes PixelPeak-hostnames resolveerden vanaf de Windows/Tailscale-testclient naar de bedoelde edge/game-nodes | PASS |
| PRX-01 | Positief | Traefik routeert alle vijf webdiensten correct | Auth/admin/map/Jellyfin gaven beschermde HTTP 302; join gaf HTTP 200; adminroute daarna succesvol geopend als test-admin | PASS |
| PRX-02 | Negatief | Jellyfin 8096 niet rechtstreeks bereikbaar | Windows/Tailscale-client: TCP/8096 naar media01 FALSE; route via jellyfin-hostname werkt wel | PASS |
| PRX-03 | Negatief | Database, backends en dashboard afgeschermd | Auth/Jellyfin/admin/invite/map-backend-, database- en dashboardpoorten vanaf Windows/Tailscale FALSE; lokale campuszijde niet afzonderlijk getest | PASS |
| WEB-01 | Positief | Uitnodigingspagina zonder login lokaal en via VPN | Tailscale HTTPS HTTP 200 en browserbewijs; lokale campuszijde nog niet getest | BLOCKED |
| WEB-02 | Segmentatie | Alleen edge01 bereikt uitnodigingsbackend | edge01 bereikte admin/invite/Jellyfin/map; media01 bereikte game-map niet; game01 bereikte media-invite/admin niet | PASS |
| JEL-01 | Positief | OIDC-login en afspelen testbestand | OIDC-login als `test-media` slaagt, maar Jellyfin toont daarna `Nothing here. Ask an administrator to create a library.`; geen bestand zichtbaar of afspeelbaar | FAIL |
| JEL-02 | Negatief | Playtester zonder mediagroep geweigerd | Groepsbinding toegevoegd | NOT TESTED |
| IAM-01 | MFA | Adminapp vereist IT-groep en TOTP | test-admin bereikte live de adminapp, de app toonde pp-it-admins en Jason bevestigde dat de TOTP-uitdaging tijdens deze login werd gevraagd en correct ingevuld | PASS |
| IAM-02 | Negatief | Identity-header omzeilt forward auth niet | Zelf aangeleverde identityheaders naar admin/map/jellyfin gaven alle drie HTTP 302 zonder sessie | PASS |
| IAM-03 | Enrollment | Geldige tijdsgebonden invite maakt pending account | Enrollment-stages gecontroleerd | NOT TESTED |
| IAM-04 | Negatief | Ongeldige, verlopen en hergebruikte invite geweigerd | Invite verplicht; functionele test ontbreekt | NOT TESTED |
| IAM-05 | Least privilege | Pending account krijgt geen servicerechten | Pending-groep aanwezig | NOT TESTED |
| IAM-06 | Lifecycle | Goedkeuring en offboarding wijzigen bedoelde rechten | Lifecycle beschreven | NOT TESTED |
| MAP-01 | Positief | Mapviewer ziet kaart via Traefik | Backend bereikbaar vanaf edge01 | NOT TESTED |
| MAP-02 | Negatief | Gebruiker zonder mapgroep geweigerd | Aangemelde `test-admin` (alleen zichtbaar als `pp-it-admins`) kreeg bij map.pixelpeak.test een echte Authentik-pagina `Permission denied` | PASS |
| MAP-03 | Segmentatie | Directe backendtoegang en headerspoofing geweigerd | Directe game01:8080-test FALSE en spoofingrequest naar map gaf HTTP 302 | PASS |
| FAIL-01 | Uitval | Beschermde diensten reageren veilig bij IdP-uitval; invite blijft bereikbaar | Uitvaltest ontbreekt | NOT TESTED |
| MC-01 | Positief | Gewhiteliste playtester kan Minecraft joinen | TCP-bereikbaarheid vastgesteld | NOT TESTED |
| MC-02 | Negatief | Niet-toegelaten externe gebruiker geweigerd; RCON gesloten | RCON TCP/25575 is vanaf de Windows/Tailscale-client gesloten; niet-toegelaten Tailscale-identiteit en whitelist zijn nog niet getest | BLOCKED |

## Uitgevoerde resourcetest PVE-01

- Datum: 11 december 2026.
- Uitvoerder: Jason De Smet.
- Preconditie: toegang tot Proxmox als beheerder.
- Actie: pvesh get /cluster/resources --type vm.
- Aanvullende controle: qm config per VM.
- Verwacht: maximaal 5 vCPU, 15 GiB RAM en 75 GiB disk.
- Werkelijk: 5 vCPU, 10.5 GiB RAM en 50 GiB disk.
- Status: PASS.
- Bewijs: ../../proxmox/vm-inventory.md.
- Aanvullend screenshot: nog toe te voegen.
- Issue: geen afwijking vastgesteld.

## Registratie per acceptatietest

Gebruik voor iedere uitgevoerde test onderstaande velden:

- Test-ID:
- Datum:
- Uitvoerder:
- Precondities:
- Gebruikte identiteit:
- Concrete actie:
- Verwacht resultaat:
- Werkelijk resultaat:
- Status: PASS / FAIL / BLOCKED
- Bewijsbestand:
- Issue of afwijking:

NOT TESTED is uitsluitend een tijdelijke werkstatus.
Een niet-uitgevoerde test wordt niet als PASS beschouwd.

## Bekende aandachtspunten

- Docker-netwerksegmentatie op media01 is gerealiseerd en technisch gecontroleerd.
- Minecraft gebruikt specifieke LAN- en Tailscale-poortbindings.
- IPv6-afscherming is niet volledig bewezen.
- Proxmox-firewall is uitgeschakeld.
- HTTPS-dekking en certificaatvertrouwen zijn niet volledig gevalideerd.
- Afzonderlijke Tailscale-gebruikersrollen moeten worden getest.
- Jellyfin-groepsbinding werd gecorrigeerd; hertest vereist.

Zie risk-register.md en ../operations/incident-report.md.

## Bewijs

Bewijsbestanden worden opgeslagen in evidence/.

Screenshots moeten testcontext bevatten.
Wachtwoorden, tokens, cookies, uitnodigingslinks,
TOTP-codes en publieke IP-adressen worden geredigeerd.

Configuratiecontrole alleen is geen bewijs dat
een functionele acceptatietest geslaagd is.

## Live registratie 11 december 2026

### DNS-01, PRX-01, PRX-02, PRX-03 en WEB-01

- Uitvoerder: Jason De Smet / Codex-assisted testuitvoering.
- Client: Windows-testclient via Tailscale; geen credentials of tokens opgeslagen.
- DNS-01: `jellyfin`, `map`, `mc`, `auth`, `admin` en `join` resolveerden allemaal succesvol. Exacte adressen zijn niet in het bewijsbestand herhaald. Bewijs: [DNS-01-01-resolution.txt](evidence/DNS-01-01-resolution.txt).
- PRX-01: status-only HTTPS-controle gaf `302` voor beschermde routes en `200` voor `join`; HTTP gaf voor alle vijf `301`; daarna toonde de browser de adminapp voor `test-admin`. Bewijs: [PRX-01-01-routes.txt](evidence/PRX-01-01-routes.txt) en [IAM-01-01-admin-authorized.png](evidence/IAM-01-01-admin-authorized.png).
- PRX-02/03: directe TCP-tests vanaf de Windows/Tailscale-client naar media- en game-backends waren `FALSE`; RCON `25575` was `FALSE`. Bewijs voor Jellyfin: [PRX-02-01-direct-jellyfin-denied.txt](evidence/PRX-02-01-direct-jellyfin-denied.txt). Database en dashboard zijn nog niet volledig als eindgebruikertest bewezen.
- Bij een tussenrun gaf curl zonder proxy tijdelijk DNS-fout `000`; met expliciete proxy-bypass en herhaalde Resolve-DnsName-controle slaagden alle HTTPS-routes opnieuw. Dit is een client/proxy-observatie en geen infrastructuur-PASS voor campus-DNS.
- WEB-01: de invitepagina is zonder login geopend en als echte browserafbeelding opgeslagen. Bewijs: [WEB-01-01-invite.png](evidence/WEB-01-01-invite.png). De lokale campuszijde blijft open.
- WEB-02: edge01 bereikte admin/invite/Jellyfin/map; media01 bereikte game-map niet; game01 bereikte media-invite/admin niet. Bewijs: [WEB-02-01-source-segmentation.txt](evidence/WEB-02-01-source-segmentation.txt).
- VPN-04 deeltest: TCP/22 vanaf deze Windows-client naar de drie LAN-zijden was FALSE en naar de drie Tailscale-zijden TRUE. De netwerklaag is bewezen; rol-/sleutelweigering nog niet. Bewijs: [VPN-04-01-ssh-scope.txt](evidence/VPN-04-01-ssh-scope.txt).

### IAM-01

- Verwacht: alleen `pp-it-admins` krijgt toegang en de Authentik-flow vraagt TOTP.
- Werkelijk: `test-admin` zag de live adminpagina met gebruikersnaam, naam en groep `pp-it-admins`.
- Bewijs: [IAM-01-01-admin-authorized.png](evidence/IAM-01-01-admin-authorized.png).
- Status: PASS. Jason bevestigde dat de TOTP-uitdaging tijdens deze login werd gevraagd en correct ingevuld; de eindpagina toont de geautoriseerde test-admin en pp-it-admins.

### MAP-02

- Uitvoerder: Jason De Smet / Codex-assisted browser testuitvoering.
- Preconditie: dezelfde aangemelde browsercontext als IAM-01, identiteit `test-admin`; de pagina toont geen `pp-map-viewers`-groep.
- Actie: `https://map.pixelpeak.test/` geopend.
- Verwacht: Authentik weigert toegang zonder `pp-map-viewers`.
- Werkelijk: Authentik toonde `Permission denied` en `Request has been denied.` voor `test-admin`.
- Status: PASS.
- Bewijs: [MAP-02-01-admin-denied.png](evidence/MAP-02-01-admin-denied.png).

### IAM-02 en MAP-03

- Zelf aangeleverde `X-authentik-*` headers zonder Authentik-sessie omzeilden geen route: admin, map en jellyfin gaven HTTP 302.
- De kaartbackend op game01 gaf vanaf de Windows/Tailscale-client geen TCP-verbinding op poort 8080.
- Status: PASS voor de externe testclient.
- Bewijs: [IAM-02-01-header-spoof-denied.txt](evidence/IAM-02-01-header-spoof-denied.txt) en [MAP-03-01-backend-spoof-denied.txt](evidence/MAP-03-01-backend-spoof-denied.txt).

### JEL-01

- Uitvoerder: Jason De Smet / Codex-assisted browser testuitvoering.
- Preconditie: nieuwe Jellyfin-browsercontext; OIDC-login als `test-media` werd doorlopen.
- Verwacht: `test-media` ziet de gedeelde Jellyfin-library en kan één testbestand direct afspelen.
- Werkelijk: login slaagt en de library-ACL is persistent opgeslagen, maar de librarypagina toont `Movies`, teller `0` en `No Items are currently available.`. Er was geen bestand om af te spelen.
- Status: FAIL. Dit is een functionele configuratiefout na succesvolle OIDC-authenticatie, geen PASS.
- Eerdere observatie: een Save-call gaf HTTP 401, maar de actieve sessie was toen niet betrouwbaar vastgelegd; de paginaheading `test-media` was de doelgebruiker en niet noodzakelijk de ingelogde gebruiker.
- Herstelactie uitgevoerd: in een bevestigde root-sessie is `PixelPeak Movies` geselecteerd en opgeslagen; Jellyfin toonde `Settings saved.`.
- Persistentie: na reload bleef `PixelPeak Movies` aangevinkt. Bewijs: [JEL-01-01-policy-save-unauthorized.txt](evidence/JEL-01-01-policy-save-unauthorized.txt) en [JEL-01-02-policy-persistent.png](evidence/JEL-01-02-policy-persistent.png).
- Resterende stap: controleer als root Dashboard > Libraries > PixelPeak Movies, bevestig het `/media`-pad en voer `Scan library files` uit; controleer daarna opnieuw als `test-media` en speel het testbestand af. Bewijs: [JEL-01-03-test-media-library-zero-items.png](evidence/JEL-01-03-test-media-library-zero-items.png).

### MC-02 deeltest

- TCP/25575 (RCON) was vanaf de Windows/Tailscale-client niet bereikbaar; TCP/25565 was wel bereikbaar.
- Status: RCON-deel PASS; de test met een niet-toegelaten Tailscale-identiteit en de Minecraft-whitelist blijven BLOCKED.
- Bewijs: [MC-02-01-rcon-denied.txt](evidence/MC-02-01-rcon-denied.txt).
