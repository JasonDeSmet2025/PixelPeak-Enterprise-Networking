# ADR-001 - Verdeling over drie virtuele machines

Status: Geimplementeerd.

## Beslissing

De infrastructuur wordt verdeeld over edge01,
media01 en game01.

## Motivatie

- Scheiding van netwerkdiensten en applicaties.
- Beperking van de impact van storingen.
- Afzonderlijk beheer van de verschillende diensten.
- Respecteren van het Proxmox-resourcebudget.

## Gevolgen

Meer netwerkconfiguratie en beheer, maar een
duidelijkere scheiding van verantwoordelijkheden.
