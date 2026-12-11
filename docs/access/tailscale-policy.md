# Tailscale toegangsbeleid

## Implementatie

Het actieve Tailscale-beleid is gecontroleerd op 11 december 2026.

Het beleid gebruikt apparaat-tags, gebruikersgroepen en grants.
Verbindingen die niet expliciet toegestaan zijn, worden standaard geweigerd.

## Apparaat-tags

| VM | Functionele tag |
|---|---|
| edge01 | tag:edge |
| media01 | tag:media |
| game01 | tag:game |

De toewijzing van tags wordt beheerd door autogroup:admin.

## Toegangsmatrix

| Bron | Bestemming | Protocol en poort | Doel |
|---|---|---|---|
| autogroup:admin | edge, media, game | TCP 22 | SSH-beheer |
| autogroup:member | edge | TCP/UDP 53 | DNS |
| autogroup:member | edge | TCP 80, 443 | Webdiensten |
| tag:edge | tag:media | TCP 9000 | Authentik |
| Minecraft-playtesters | tag:game | TCP 25565 | Minecraft |

## Autorisatie

Tailscale bepaalt welke netwerkverbindingen toegestaan zijn.
Authentik bepaalt welke webapplicaties een gebruiker mag gebruiken.
Minecraft gebruikt aanvullend een whitelist.

De Minecraft-groep bevat tijdens de inventarisatie één gebruiker.

## Tailscale SSH

Het bestaande beleid bevat een SSH-regel waarmee tailnetleden
als root verbinding kunnen maken met eigen apparaten.
Deze regel is behouden in de configuratie-export.

De noodzaak en effectieve reikwijdte van deze regel moeten
afzonderlijk worden beoordeeld.

## Split DNS

Het interne domein is pixelpeak.test.
De Tailscale DNS-server bevindt zich op 100.90.146.57.

Zie [DNS-documentatie](../../edge01/dns/README.md).

## Configuratie-export

Zie [policy.hujson](../../edge01/tailscale/policy.hujson).

De persoonlijke gebruikersidentiteit is vervangen door een placeholder.
Het bestand is daarom een gesaniteerde configuratie-export en kan niet
ongewijzigd worden geïmporteerd in het actieve tailnet.

## Verificatie

- Actieve grants gecontroleerd.
- Geen algemene wildcard-toegangsregel vastgesteld.
- DNS-resolutie via Tailscale gecontroleerd.
- Effectieve apparaattags moeten nog afzonderlijk worden bevestigd.
- VPN-01 tot en met VPN-04 moeten nog formeel worden getest.
- Positieve en negatieve toegangstesten met verschillende identiteiten
  zijn noodzakelijk voor volledige acceptatie.
