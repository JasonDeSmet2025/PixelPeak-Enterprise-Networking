# ADR-006 - Backendbeveiliging en Docker

Status: Gedeeltelijk geimplementeerd.

## Beslissing

Docker-services worden beschermd door specifieke
poortbindings, DOCKER-USER-regels en toegangsbeleid.

## Motivatie

- Directe toegang tot webbackends beperken.
- Reverse proxy als centraal toegangspunt.
- Database niet publiceren.
- Minecraft en webdiensten afzonderlijk beveiligen.

## Gevolgen

Firewallregels moeten persistent blijven.

## Openstaande verbeteringen

- Docker-netwerksegmentatie op media01.
- Expliciete Minecraft-poortbindings.
- IPv6-afscherming.
- Aanvullende Proxmox-filtering onderzoeken.
- Negatieve toegangstesten uitvoeren.
