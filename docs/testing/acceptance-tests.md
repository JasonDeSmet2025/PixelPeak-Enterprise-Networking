# Acceptatietesten PixelPeak Studios

Bron: Enterprise Networking, hoofdstuk 11, sectie 7.
Uitvoerder: Jason De Smet.
Inventarisatiedatum: 11 december 2026.

## Centrale testmatrix

| ID | Type | Verwacht resultaat | Huidige observatie | Status |
|---|---|---|---|---|
| PVE-01 | Resource | Binnen CPU-, RAM- en diskbudget | 5 vCPU, 10.5 GiB RAM, 50 GiB disk | PASS |
| SEC-01 | Negatief | Guest bereikt geen interne of managementzone | Volledige zonetest ontbreekt | NOT TESTED |
| SEC-02 | Negatief | Staff of playtester bereikt geen beheerinterface | Groepsbeleid aanwezig | NOT TESTED |
| MGT-01 | Positief | IT-beheerder bereikt VM via SSH | SSH naar drie VM's gelukt; roltest nog nodig | NOT TESTED |
| VPN-01 | Positief | Media-user bereikt Jellyfin via Tailscale en Authentik | Volledige gebruikerstest ontbreekt | NOT TESTED |
| VPN-02 | Positief | Playtester bereikt game01 TCP 25565 | TCP-verbinding via Tailscale gelukt; rolcontext nog vastleggen | NOT TESTED |
| VPN-03 | Negatief | Media-only gebruiker bereikt Minecraft niet | Afzonderlijke VPN-identiteit nodig | NOT TESTED |
| VPN-04 | Gelaagd | Proxy bereikbaar, Jellyfin en ongeautoriseerde SSH geweigerd | Volledige roltest ontbreekt | NOT TESTED |
| DNS-01 | Positief | Correcte Split DNS voor Jellyfin, kaart en Minecraft | Tailscale-resolutie gelukt; campustest ontbreekt | NOT TESTED |
| PRX-01 | Positief | Traefik routeert alle vijf webdiensten correct | Routes aanwezig; volledige test ontbreekt | NOT TESTED |
| PRX-02 | Negatief | Jellyfin 8096 niet rechtstreeks bereikbaar | DOCKER-USER-regels aanwezig | NOT TESTED |
| PRX-03 | Negatief | Database, backends en dashboard afgeschermd | Gedeeltelijke configuratiecontrole | NOT TESTED |
| WEB-01 | Positief | Uitnodigingspagina zonder login lokaal en via VPN | Route aanwezig | NOT TESTED |
| WEB-02 | Segmentatie | Alleen edge01 bereikt uitnodigingsbackend | Firewallregels aanwezig | NOT TESTED |
| JEL-01 | Positief | OIDC-login en afspelen testbestand | Functionele test ontbreekt | NOT TESTED |
| JEL-02 | Negatief | Playtester zonder mediagroep geweigerd | Groepsbinding toegevoegd | NOT TESTED |
| IAM-01 | MFA | Adminapp vereist IT-groep en TOTP | Groepsbinding en TOTP-stage aanwezig | NOT TESTED |
| IAM-02 | Negatief | Identity-header omzeilt forward auth niet | Spoofingtest ontbreekt | NOT TESTED |
| IAM-03 | Enrollment | Geldige tijdsgebonden invite maakt pending account | Enrollment-stages gecontroleerd | NOT TESTED |
| IAM-04 | Negatief | Ongeldige, verlopen en hergebruikte invite geweigerd | Invite verplicht; functionele test ontbreekt | NOT TESTED |
| IAM-05 | Least privilege | Pending account krijgt geen servicerechten | Pending-groep aanwezig | NOT TESTED |
| IAM-06 | Lifecycle | Goedkeuring en offboarding wijzigen bedoelde rechten | Lifecycle beschreven | NOT TESTED |
| MAP-01 | Positief | Mapviewer ziet kaart via Traefik | Backend bereikbaar vanaf edge01 | NOT TESTED |
| MAP-02 | Negatief | Gebruiker zonder mapgroep geweigerd | Groepsbinding aanwezig | NOT TESTED |
| MAP-03 | Segmentatie | Directe backendtoegang en headerspoofing geweigerd | Media01 naar kaartbackend geweigerd | NOT TESTED |
| FAIL-01 | Uitval | Beschermde diensten reageren veilig bij IdP-uitval; invite blijft bereikbaar | Uitvaltest ontbreekt | NOT TESTED |
| MC-01 | Positief | Gewhiteliste playtester kan Minecraft joinen | TCP-bereikbaarheid vastgesteld | NOT TESTED |
| MC-02 | Negatief | Niet-toegelaten externe gebruiker geweigerd; RCON gesloten | RCON uitgeschakeld in Compose | NOT TESTED |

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
