# ADR-004 - Centrale identity provider

Status: Geimplementeerd; validatie loopt.

## Beslissing

Authentik verzorgt centraal identiteitsbeheer.

## Motivatie

- Groepsgebaseerde toegangscontrole.
- Single sign-on voor Jellyfin.
- Forward authentication voor webapplicaties.
- TOTP voor administratieve toegang.
- Uitnodigingsgebaseerde registratie.

## Gevolgen

Beschikbaarheid van beschermde applicaties is
afhankelijk van Authentik.

De fail-closed werking moet worden getest.
