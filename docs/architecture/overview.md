# PixelPeak Studios - Architectuuroverzicht

## Doel

PixelPeak Studios beschikt over een geïntegreerde infrastructuur voor
mediaconsumptie, Minecraft-playtesting, accountbeheer en beveiligde
toegang tot interne applicaties.

## Architectuurdiagram

```mermaid
flowchart TD
    LAN["Campusnetwerk"]
    Remote["Externe gebruikers"]
    VPN["Tailscale VPN"]
    DNS["Split DNS"]

    subgraph PVE["Proxmox - vmbr0"]
        subgraph EDGE["edge01 - 10.20.27.141"]
            Proxy["Traefik reverse proxy"]
        end

        subgraph MEDIA["media01 - 10.20.27.142"]
            Auth["Authentik"]
            DB["PostgreSQL"]
            Jelly["Jellyfin"]
            Admin["Adminapp"]
            Join["Enrollmentpagina"]
        end

        subgraph GAME["game01 - 10.20.27.143"]
            MC["Minecraft TCP 25565"]
            Render["MinedMap renderer"]
            Map["Map viewer"]
        end
    end

    Remote --> VPN
    VPN -. DNS .-> DNS
    LAN -. DNS .-> DNS
    DNS -. Naamresolutie .-> Proxy

    LAN --> Proxy
    VPN --> Proxy

    Proxy -->|9000| Auth
    Proxy -->|8096| Jelly
    Proxy -->|8081| Admin
    Proxy -->|8082| Join
    Proxy -->|8080| Map

    Auth -->|5432| DB
    Jelly -. OIDC .-> Auth
    Proxy -. Forward Auth .-> Auth

    LAN -->|25565| MC
    VPN -->|25565| MC

    MC -->|Werelddata| Render
    Render -->|Kaartbestanden| Map
```

Het diagram toont de functionele architectuur. De pijlen stellen
verkeersstromen voor en betekenen niet dat iedere gebruiker automatisch
toegang heeft tot de betreffende dienst.

## Serverrollen

| Server | Rol | LAN-IP | Tailscale-IP |
|---|---|---|---|
| edge01 | Reverse proxy | 10.20.27.141 | 100.90.146.57 |
| media01 | Identiteit en applicaties | 10.20.27.142 | 100.101.10.36 |
| game01 | Minecraft en wereldkaart | 10.20.27.143 | 100.96.19.7 |

## Applicaties en verkeersstromen

| Dienst | Hostnaam | Backend | Toegangsmechanisme |
|---|---|---|---|
| Authentik | auth.pixelpeak.test | media01:9000 | Centrale identiteit |
| Jellyfin | jellyfin.pixelpeak.test | media01:8096 | OIDC |
| Adminapp | admin.pixelpeak.test | media01:8081 | Authentik Forward Auth |
| Enrollment | join.pixelpeak.test | media01:8082 | Uitnodigingsproces |
| Wereldkaart | map.pixelpeak.test | game01:8080 | Authentik Forward Auth |
| Minecraft | game01 | game01:25565 | Netwerkbeleid en whitelist |

## Netwerkarchitectuur

- Campusnetwerk: 10.20.0.0/16.
- Projectsubnet: 10.20.27.0/24.
- Alle VM's zijn aangesloten op vmbr0.
- Tailscale verzorgt externe netwerktoegang.
- Split DNS ondersteunt interne naamresolutie.
- Traefik vormt het centrale toegangspunt voor webapplicaties.
- Minecraft gebruikt een afzonderlijke TCP-verbinding.

## Beveiligingslagen

1. Netwerktoegang via campusnetwerk en Tailscale.
2. Hostfirewalls en Docker-firewallregels.
3. Reverse proxy en applicatierouting.
4. Centrale authenticatie via Authentik.
5. Groepsgebonden autorisatie.
6. Applicatiespecifieke beveiliging, waaronder de Minecraft-whitelist.

## Trust boundaries

- Campusnetwerk tegenover externe gebruikers.
- Tailscale tegenover het lokale VM-netwerk.
- Reverse proxy tegenover applicatiebackends.
- Identiteitsprovider tegenover applicaties.
- Applicatiecontainers tegenover de database.
- Minecraft-server tegenover de wereldkaartviewer.

## Geimplementeerde beveiligingsmaatregelen

- Media01 gebruikt afzonderlijke Docker-netwerken voor applicaties,
  identiteit en database.
- PostgreSQL gebruikt een intern netwerk zonder gepubliceerde hostpoort.
- Minecraft gebruikt specifieke LAN- en Tailscale-poortbindings.
- SSH-beheer verloopt uitsluitend via Tailscale en publieke sleutels.
- Rootlogin en wachtwoordauthenticatie via SSH zijn uitgeschakeld.
- MinedMap wordt uitsluitend handmatig gestart.

## Bekende aandachtspunten

- Niet alle HTTPS-routes en certificaatvertrouwensketens zijn gevalideerd.
- De effectieve toegangsrechten moeten verder worden gecontroleerd
  met positieve en negatieve acceptatietesten.
- Campusgebonden tests vereisen toegang tot het campusnetwerk.
- Backup en herstel van persistente applicatiedata zijn nog niet gevalideerd.


## Gerelateerde documentatie

- [Resourcebudget](resource-budget.md)
- [VM-inventaris](../../proxmox/vm-inventory.md)
- [Proxmox-netwerkplan](../../proxmox/network-plan.md)
- [IP-plan](../network/ip-plan.md)
- [Reverse proxy](../access/reverse-proxy.md)
- [Identity access matrix](../access/identity-access-matrix.md)
- [Acceptatietesten](../testing/acceptance-tests.md)
