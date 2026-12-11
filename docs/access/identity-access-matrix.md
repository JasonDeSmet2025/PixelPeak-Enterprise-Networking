# Identity Access Matrix

Verificatiedatum: 11 december 2026.

## Gebruikersgroepen

| Groep | Testgebruikers | Functie |
|---|---|---|
| pp-it-admins | test-admin | IT-beheer |
| pp-media-users | test-media | Mediatoegang |
| pp-map-viewers | test-map | Wereldkaart bekijken |
| pp-playtesters | test-player | Minecraft-playtesting |
| pp-pending-players | test-pending, test-invite-02 | Wachten op goedkeuring |

Alle PixelPeak-groepen hebben geen superuserprivileges.
Het afzonderlijke akadmin-account heeft wel superuserprivileges.

## Toegangsmatrix

| Groep | Adminapp | Jellyfin | Wereldkaart | Minecraft |
|---|---|---|---|---|
| pp-it-admins | Ja + TOTP | Nee | Nee | Nee |
| pp-media-users | Nee | Ja | Nee | Nee |
| pp-map-viewers | Nee | Nee | Ja | Nee |
| pp-playtesters | Nee | Nee | Nee | Voorwaardelijk |
| pp-pending-players | Nee | Nee | Nee | Nee |

De matrix beschrijft het beoogde toegangsbeleid bij afzonderlijke
groepslidmaatschappen. Effectieve toegang moet functioneel worden getest.

Minecraft vereist afzonderlijke Tailscale-autorisatie voor VPN-toegang
en een vermelding op de Minecraft-whitelist.
Authentik-groepslidmaatschap alleen verleent geen Minecraft-toegang.

## Applicatiebeveiliging

| Applicatie | Provider | Vereiste groep |
|---|---|---|
| PixelPeak Adminapp | Proxy Provider / Forward Auth | pp-it-admins |
| PixelPeak Jellyfin | OAuth2 / OpenID Connect | pp-media-users |
| PixelPeak Map | Proxy Provider / Forward Auth | pp-map-viewers |

Alle drie de applicaties gebruiken policy engine mode ALL.
De groepsbindingen zijn ingeschakeld.

## Multifactor-authenticatie

De Adminapp gebruikt de authorization flow
pixelpeak-adminapp-authorization.

| Volgorde | Fase |
|---|---|
| 10 | pixelpeak-adminapp-totp-validation |
| 20 | default-provider-authorization-consent |

De authenticatorvalidatie is als volgt geconfigureerd:

- Alleen TOTP-authenticators toegestaan.
- Laatste validatiedrempel: seconds=0.
- Gebruikers zonder authenticator moeten deze configureren.
- Configuratiefase: default-authenticator-totp-setup.

De provider heeft een tokenvaliditeit van 24 uur.

## Pending-accounts

Nieuwe accounts worden via de enrollment-flow inactief aangemaakt
en toegevoegd aan pp-pending-players.

De bestaande testaccounts test-pending en test-invite-02 zijn actief,
maar behoren uitsluitend tot de pending-groep.

Deze accounts kunnen gebruikt worden voor negatieve toegangstesten.

## Uitgevoerde correctie

Op 11 december 2026 werd vastgesteld dat de Jellyfin-applicatie
geen groepsbinding had.

De groep pp-media-users werd toegevoegd als ingeschakelde binding,
met volgorde 0 en failure result Don't Pass.

De configuratiewijziging is gecontroleerd in de Authentik-interface.
De actuele Group Mapping voor Jellyfin deelt `PixelPeak Movies` met de groep
`pp-media-users`, zonder adminrechten. De mapping wordt bij iedere login
declaratief toegepast. De actuele bewijsbestanden staan in
[JEL-01-05-group-mapping.png](../testing/evidence/jellyfin/JEL-01-05-group-mapping.png)
en [JEL-01-04-test-media-playback.png](../testing/evidence/jellyfin/JEL-01-04-test-media-playback.png).

## Verificatiestatus

- Gebruikersgroepen gecontroleerd.
- Individuele groepslidmaatschappen gecontroleerd.
- Applicatiebindings gecontroleerd.
- TOTP-configuratie gecontroleerd.
- Enrollment-configuratie gecontroleerd.
- JEL-01, JEL-02, IAM-01, IAM-02, IAM-03 en IAM-04 zijn PASS volgens de actuele
  [acceptatiematrix](../testing/acceptance-tests.md).
- IAM-05 blijft BLOCKED voor het nog ontbrekende Minecraft/VPN-deel.
- IAM-06 blijft BLOCKED omdat approval en offboarding niet volledig bewezen zijn.

Relevante acceptatietesten:
IAM-01 tot IAM-06, JEL-01, JEL-02, MAP-01, MAP-02,
VPN-02, VPN-03, MC-01 en MC-02.
