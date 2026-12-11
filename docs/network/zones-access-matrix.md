# Netwerkzones en toegangscontrole

Verificatiedatum: 11 december 2026.

## Netwerkzones

| Zone | Functie |
|---|---|
| Campus | Lokale netwerktoegang |
| Tailscale | Geautoriseerde externe toegang |
| Edge | DNS en reverse proxy |
| Media | Identiteit en webapplicaties |
| Gaming | Minecraft en wereldkaart |
| Database | Persistente Authentik-database |

## Toegangsmatrix

| Bron | Bestemming | Protocol/poort | Beoogd beleid | Test |
|---|---|---|---|---|
| IT-beheerder | Drie VM's | TCP 22 | Toestaan | MGT-01 |
| Tailscale-lid | edge01 | TCP/UDP 53 | Toestaan | DNS-01 |
| Tailscale-lid | edge01 | TCP 80/443 | Toestaan | VPN-04 |
| edge01 | media01 | TCP 9000 | Authentik toestaan | PRX-01 |
| edge01 | media01 | TCP 8096 | Jellyfin toestaan | PRX-02 |
| edge01 | media01 | TCP 8081 | Adminapp toestaan | IAM-02 |
| edge01 | media01 | TCP 8082 | Enrollment toestaan | WEB-02 |
| edge01 | game01 | TCP 8080 | Wereldkaart toestaan | MAP-03 |
| VPN-playtester | game01 | TCP 25565 | Volgens Tailscale-grant | VPN-02 |
| Campusclient | game01 | TCP 25565 | Minecraft-whitelist vereist | MC-01 |
| VPN-gebruiker zonder playtestrechten | game01 | TCP 25565 | Weigeren | VPN-03 |
| Eindgebruiker | Web-backends | Directe backendpoorten | Weigeren | PRX-02 |
| Eindgebruiker | PostgreSQL | TCP 5432 | Weigeren | SEC-01 |
| Niet-beheerder | Beheerinterfaces | Beheerpoorten | Weigeren | SEC-02 |

## Gecontroleerde observaties

- SSH via Tailscale naar de drie VM's werkte.
- Edge01 kon de wereldkaartbackend bereiken.
- Edge01 kon de Jellyfin-backend bereiken.
- Media01 kon de wereldkaartbackend niet rechtstreeks bereiken.
- PostgreSQL heeft geen gepubliceerde hostpoort.
- De actieve Tailscale-grants zijn gecontroleerd.

Deze observaties vervangen geen volledige acceptatietesten.

## Openstaande beperkingen

- Media01 gebruikt nog een gedeeld Docker-netwerk.
- Minecraft gebruikt specifieke LAN- en Tailscale-poortbindings.
- Niet alle negatieve toegangstesten zijn uitgevoerd.
- Afzonderlijke Tailscale-identiteiten moeten worden getest.
- De volledige firewallconfiguratie moet nog worden verzameld.

Applicatieautorisatie wordt afzonderlijk beschreven in
docs/access/identity-access-matrix.md.
