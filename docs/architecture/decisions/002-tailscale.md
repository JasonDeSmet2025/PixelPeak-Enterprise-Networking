# ADR-002 - Tailscale als VPN

Status: Geimplementeerd.

## Beslissing

Tailscale wordt gebruikt voor externe toegang.

## Motivatie

- Versleutelde verbindingen.
- Toegang zonder publieke applicatiepoorten.
- Centraal beheer van grants en tags.
- Ondersteuning van split DNS.

## Gevolgen

Toegang is afhankelijk van Tailscale-identiteiten
en correcte beleidsregels.

Afzonderlijke identiteitstesten staan nog open.
