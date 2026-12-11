# Enrollment Lifecycle

Verificatiedatum: 11 december 2026.

## Registratie

Registratiepagina: https://join.pixelpeak.test

Authentik-flow: pixelpeak-player-enrollment.

| Volgorde | Fase | Functie |
|---|---|---|
| 0 | pixelpeak-invitation-stage | Uitnodiging controleren |
| 1 | pixelpeak-enrollment-prompt | Registratiegegevens verzamelen |
| 2 | pixelpeak-enrollment-write | Account aanmaken |
| 4 | pixelpeak-enrollment-redirect | Registratiebevestiging |

## Accountconfiguratie

- Registratie zonder uitnodiging is uitgeschakeld.
- Nieuwe accounts worden inactief aangemaakt.
- Gebruikerstype: External.
- Gebruikerspad: users.
- Standaardgroep: pp-pending-players.
- Geen automatische loginfase.
- Redirect: https://join.pixelpeak.test/?registered=1

## Goedkeuring

1. Controleer de aanvraag en identiteit.
2. Verwijder het pending-groepslidmaatschap.
3. Voeg de gebruiker toe aan pp-playtesters.
4. Activeer het account.
5. Ken indien nodig Tailscale-toegang toe.
6. Voeg de Minecraft-gebruikersnaam toe aan de whitelist.
7. Controleer de effectieve toegangsrechten.

## Offboarding

1. Deactiveer het Authentik-account.
2. Verwijder de groepslidmaatschappen.
3. Trek actieve sessies en relevante tokens in.
4. Verwijder de Tailscale-autorisatie.
5. Verwijder de Minecraft-whitelistvermelding.
6. Controleer dat toegang geweigerd wordt.

## Verificatiestatus

De enrollment-configuratie is gecontroleerd in Authentik.

De bestaande pending-testaccounts zijn actief, maar behoren
uitsluitend tot pp-pending-players.

Goedkeuring en offboarding zijn beschreven als beheerprocedure.
De volledige functionele werking moet nog worden getest.

| Test | Onderwerp | Status |
|---|---|---|
| IAM-03 | Geldige uitnodiging | Te testen |
| IAM-04 | Ongeldige of verlopen uitnodiging | Te testen |
| IAM-05 | Pending-account zonder rechten | Te testen |
| IAM-06 | Goedkeuring en offboarding | Te testen |

Uitnodigingslinks, wachtwoorden en tokens worden niet gepubliceerd.
