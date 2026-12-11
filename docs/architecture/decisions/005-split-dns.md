# ADR-005 - Split DNS

Status: Geimplementeerd; validatie loopt.

## Beslissing

Dnsmasq verzorgt afzonderlijke DNS-antwoorden
voor campus- en Tailscale-clients.

## Motivatie

- Dezelfde hostnames op beide netwerken.
- Rechtstreekse routering via het juiste netwerk.
- Geen publieke DNS-zone nodig.

## Gevolgen

Twee DNS-configuraties moeten consistent blijven.
De campusclienttest staat nog open.
