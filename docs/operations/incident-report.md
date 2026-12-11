# Incidentrapport - Jellyfin-autorisatie

## Incidentgegevens

| Onderdeel | Waarde |
|---|---|
| Incident-ID | INC-001 |
| Datum | 11 december 2026 |
| Dienst | Jellyfin |
| Component | Authentik |
| Categorie | Autorisatie |
| Ernst | Potentieel hoog |
| Status | Configuratie gecorrigeerd, functioneel gevalideerd |

## Probleembeschrijving

Tijdens de controle van de Authentik-applicaties werd
vastgesteld dat PixelPeak Jellyfin geen groepsbinding had.

Hierdoor werd het vereiste lidmaatschap van pp-media-users
niet op Authentik-applicatieniveau afgedwongen.

## Verwacht gedrag

Uitsluitend gebruikers met het groepslidmaatschap
pp-media-users mogen via Authentik toegang krijgen tot Jellyfin.

## Onderzoek

1. De Authentik-applicaties werden gecontroleerd.
2. De Adminapp had een actieve groepsbinding.
3. Bij Jellyfin ontbrak de groepsbinding.
4. De groep pp-media-users bestond reeds.
5. De groepsbinding van de wereldkaart was correct ingesteld.

## Technische oorzaak

De vereiste groepsbinding ontbrak bij de Jellyfin-applicatie.

Waarom deze binding oorspronkelijk ontbrak, is niet vastgesteld.

## Potentiele impact

Gebruikers zonder mediarechten konden mogelijk de
OIDC-autorisatieprocedure doorlopen.

Daadwerkelijke ongeautoriseerde toegang tot Jellyfin
is niet vastgesteld. De SSO-plugin kan aanvullende
toegangsbeperkingen hebben toegepast.

## Uitgevoerde correctie

De volgende groepsbinding werd toegevoegd:

| Instelling | Waarde |
|---|---|
| Applicatie | PixelPeak Jellyfin |
| Groep | pp-media-users |
| Enabled | Ja |
| Negate result | Nee |
| Order | 0 |
| Timeout | 30 seconden |
| Failure result | Don't Pass |
| Policy engine | ALL |

## Verificatie

De nieuwe groepsbinding werd na het opslaan gecontroleerd
in de Authentik-beheerinterface.

Functionele validatie:

- JEL-01: toegelaten mediagebruiker ziet de library en speelt testmedia af.
- JEL-02: gebruiker zonder mediarechten wordt geweigerd.
- IAM-05: pending-gebruiker wordt geweigerd bij Jellyfin, admin en map.
- Het Minecraft/VPN-deel van IAM-05 blijft onbewezen en staat daarom BLOCKED
  in de actuele testmatrix.

## Preventieve maatregelen

- Controleer groepsbindings bij iedere nieuwe applicatie.
- Voer positieve en negatieve toegangstesten uit.
- Documenteer de gewenste toegangsrechten.
- Controleer bestaande sessies en lokale applicatieaccounts.
- Herhaal de autorisatiecontrole na configuratiewijzigingen.

## Conclusie

De ontbrekende groepsbinding is gecorrigeerd en de positieve en negatieve
Jellyfin-tests zijn uitgevoerd. Het resterende IAM-05-deel is als BLOCKED
gedocumenteerd; dit incident zelf is daarmee technisch afgesloten.

Er is geen bevestigde datalek of ongeautoriseerde toegang.
