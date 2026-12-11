# PixelPeak Split DNS

## Implementatie

Op edge01 draaien twee afzonderlijke dnsmasq-services.

| Service | Netwerk | IPv4-adres |
|---|---|---|
| dnsmasq.service | Campus | 10.20.27.141 |
| dnsmasq-tailscale.service | Tailscale | 100.90.146.57 |

Beide services ondersteunen TCP en UDP op poort 53.
Externe DNS-verzoeken worden doorgestuurd naar 10.20.0.1.
De services bieden geen DHCP aan op hun respectieve netwerkinterfaces.

## DNS-records

| Hostnaam | Campus | Tailscale |
|---|---|---|
| auth.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| admin.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| join.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| map.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| jellyfin.pixelpeak.test | 10.20.27.141 | 100.90.146.57 |
| mc.pixelpeak.test | 10.20.27.143 | 100.96.19.7 |

Webdiensten verwijzen naar Traefik op edge01.
Minecraft verwijst rechtstreeks naar game01.

## Configuratiebestanden

| Repositorybestand | Installatiepad |
|---|---|
| pixelpeak.conf | /etc/dnsmasq.d/pixelpeak.conf |
| dnsmasq-tailscale.conf | /etc/dnsmasq-tailscale.conf |
| dnsmasq-tailscale.service | /etc/systemd/system/dnsmasq-tailscale.service |

## Verificatie

Datum: 11 december 2026.

- Beide dnsmasq-services zijn actief.
- TCP en UDP poort 53 zijn gecontroleerd.
- Alle zes domeinnamen zijn succesvol opgelost via Tailscale.
- De campusconfiguratie is gecontroleerd.
- Effectieve DNS-resolutie vanaf een campusclient moet nog worden getest.

De volledige acceptatietest DNS-01 blijft open totdat beide
netwerkcontexten functioneel zijn getest.

## Troubleshooting

Tijdens de controle werd aanvankelijk minecraft.pixelpeak.test getest.
Deze naam bestaat niet. De geconfigureerde naam is mc.pixelpeak.test.
Na controle van de configuratie werd de juiste naam succesvol opgelost.

Er waren hiervoor geen configuratiewijzigingen nodig.
