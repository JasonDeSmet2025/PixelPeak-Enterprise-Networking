# ADR-003 - Centrale reverse proxy

Status: Geimplementeerd.

## Beslissing

Traefik op edge01 verzorgt de toegang tot webdiensten.

## Motivatie

- Centrale routering op basis van hostnames.
- Afzonderlijke backenddiensten.
- Integratie met Authentik forward authentication.
- Centraal TLS-beheer.

## Gevolgen

Edge01 is een centraal afhankelijkheidspunt.
HTTPS-dekking en certificaatvertrouwen moeten
nog volledig worden gevalideerd.
