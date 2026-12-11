# Edge01

Edge01 verzorgt Traefik, Split DNS en VPN-toegang.

De Docker Compose-configuratie bevindt zich in
traefik/compose.yml.

Deze structuur volgt het werkelijke installatiepad
/opt/pixelpeak/traefik op de VM.

## Onderdelen

- traefik/: reverse proxy en dynamische routes.
- dns/: dnsmasq en systemd-configuratie.
- tailscale/: geredigeerd toegangsbeleid.
- firewall/: firewallinventaris.

Certificaatsleutels en andere secrets worden
uitsluitend lokaal bewaard.
