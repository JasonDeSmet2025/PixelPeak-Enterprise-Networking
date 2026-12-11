# PixelPeak — Geconsolideerd read-only auditrapport

**Datum:** 2026-12-10 · **Uitvoerder:** centrale beheer- en auditagent (Copilot)
**Methodiek:** SSH (bestaande config), `sudo /usr/local/sbin/pixelpeak-audit` op media01/game01 (expliciet toegestaan), Docker CLI met student-toegang op edge01, plus read-only connectiviteitstests.
**Niet gebruikt/gelezen:** `.env`-bestanden, tokens, sleutels, certificaten, `docker compose config`. Er werd niets gewijzigd.

---

## 1. Actuele netwerktopologie

```mermaid
graph TD
    subgraph Lab1020["Labnet 10.20.0.0/16 (gateway 10.20.0.1) — groepsblok 10.20.27.x"]
        E["edge01 · 10.20.27.141<br/>Traefik :80/:443 (lab + TS)<br/>Split DNS :53 · ts 100.90.146.57"]
        M["media01 · 10.20.27.142<br/>Jellyfin :8096 · admin :8081 · invite :8082<br/>Authentik :9443/:9000 (TS-IP only)<br/>ts 100.101.10.36"]
        G["game01 · 10.20.27.143<br/>Minecraft :25565 · kaart :8080<br/>ts 100.96.19.7"]
    end
    P["jason-pc 100.74.36.100 (relay)"] -->|Tailscale| E
    P -->|"TS 25565: alleen MC-groep"| G
    E -->|proxy / forward-auth| M
    E -->|map-backend| G
    E -->|Authentik via tailscale0| M
```

- Alle drie de VM's: default route via **10.20.0.1**, labmasker **/16** ✅ (geen /24 of subnetrouter op de VM's).
- Tailscale-node per VM, eigen tailnet `tailb1f5bc.ts.net`, IPv6-ULA (fd7a::) actief.
- edge01 is enige publieke web-ingang; backends zijn alleen bereikbaar voor edge01 (zie §4).

## 2. Status per VM

| | edge01 | media01 | game01 |
|---|---|---|---|
| Hostname | edge01 ✅ | media01 ✅ | game01 ✅ |
| OS | Debian 13 trixie ✅ | Debian 13 trixie ✅ | Debian 13 trixie ✅ |
| Lab-IP | 10.20.27.141/16 ✅ | 10.20.27.142/16 ✅ | 10.20.27.143/16 ✅ |
| Tailscale | 100.90.146.57 (tag `tagged-devices` zichtbaar) | 100.101.10.36 (tag `tagged-devices` zichtbaar) | 100.96.19.7 (tag `game01`-policy) |
| Actieve services | docker, containerd, tailscaled, dnsmasq + **dnsmasq-tailscale (PixelPeak DNS)** | docker, containerd, tailscaled | docker, containerd, tailscaled |
| SSH | 0.0.0.0:22 | 0.0.0.0:22 | 0.0.0.0:22 |

## 3. Docker- en applicatieoverzicht

### edge01
| Container | Image | Status | Poorten |
|---|---|---|---|
| pixelpeak-traefik | traefik **v3.6.7 @ sha256:a9890c89…** ✅ gepind | Up 22 u | 80/443 op 10.20.27.141 **én** 100.90.146.57 ✅ |

Netwerk: `pixelpeak-proxy` (bridge). traefik-IP 172.18.0.2. Geen dashboard-publicatie zichtbaar op de host ✅.

### media01
| Container | Image | Status | Poorten |
|---|---|---|---|
| pixelpeak-server-1 (Authentik) | ghcr.io/goauthentik/server **2026.8.5** ⚠️ tag-only | Up 4 d (healthy) | 9000/9443 **alleen op TS-IP** ✅ |
| pixelpeak-worker-1 | idem ⚠️ | Up 5 d (healthy) | — |
| pixelpeak-postgresql-1 | postgres **16-alpine @ sha256:aa6cb33c…** ✅ | Up 23 u (healthy) | **niet gepubliceerd** ✅ |
| pixelpeak-jellyfin | jellyfin/jellyfin **`latest` @ sha256:fea863d0…** ⚠️ | Up 24 u (healthy) | 10.20.27.142:8096 |
| pixelpeak-adminapp | pixelpeak-adminapp:1.0.0 (lokaal gebouwd) ⚠️ | Up 3 d | 10.20.27.142:8081 |
| pixelpeak-invite | pixelpeak-invite:1.0.0 (lokaal gebouwd) ⚠️ | Up 3 d | 10.20.27.142:8082 |

Alle media-backends binden op het labadres en niet op 0.0.0.0 ✅.

### game01
| Container | Image | Status | Poorten |
|---|---|---|---|
| pixelpeak-minecraft | itzg/minecraft-server 2026.11.0-java25 @ sha256:8d5080d8… ✅ | Up 22 u (healthy) | **0.0.0.0:25565 (IPv4+IPv6)** ⚠ |
| pixelpeak-map-viewer | minedmap/viewer 2.8.0 @ sha256 ✅ | Up 22 u | 10.20.27.143:8080 ✅ |
| pixelpeak-minedmap-1 | minedmap 2.8.0 @ sha256 ✅ | Up 22 u | geen publicatie ✅ (renderer staat nonetheless aan — zie §5) |

Restant: `hello-world`-testimage op alle drie de VMs (hygiëne, laag).

## 4. Firewall- en segmentatiebevindingen

**DOCKER-USER (IPv4) media01:** voor 8096/8081/8082: ACCEPT established + ACCEPT van `10.20.27.141/32`, daarna expliciete **DROP** per poort. → alleen edge01 bereikt de backends.
**DOCKER-USER game01:** 8080: enkel edge01 + established, anders DROP. 25565: ACCEPT lab `10.20.0.0/16` + ACCEPT `tailscale0` + anders DROP.
**IPv6:** `ip6tables` kent **geen** DOCKER-USER-regels (defaults ACCEPT); Minecraft is via `:::25565` ook IPv6-gebonden (alleen link-local/ULA → in de praktijk geen pad).

### Uitgevoerde (read-only) segmentatietests
| Test | Resultaat | Conclusie |
|---|---|---|
| media01 → game01:8080 (kaart) | Connection refused (DOCKER-USER DROP) | ✅ WEB-02/MAP-03 equivalent |
| media01 → game01:25565 | open voor labbronnen | ✅ MC lokaal, zoals vereist |
| edge01 → media01:8096 | OPEN | ✅轨迹 Traefik → backend |
| edge01 → game01:8080 | OPEN | ✅ |
| edge01 → media01:5432 | refused | ✅ PRX-03 (DB niet bereikbaar, ook niet voor edge01) |
| jason-pc (relais) → 10.20.27.143:25565 | **False** | ⚠️ eerdere aantekening "PC buiten MC-groep" is **achterhaald** — ACL-check 10/12/2026: identiteit is wél lid (SEC-02). False-resultaat betrof een relais-pad zonder LAN-bereikbaarheid; herbekennen via echt LAN-pad (V1) |
| jason-pc → 100.96.19.7:25565 | False | ⚠️ idem — later (via ULA) wél TCP-success vanop dezelfde tailnet-identiteit; IPv4-test met lidmaatschap herhalen (V2) |
| edge01 → 100.101.10.36:9443 | refused (Verbinding weigeren) | ℹ️ Authentik enkel via IPv4-labpad naar edge01 bereikbaar; Traefik-proxy moet media01:9443 over tailscale0 of lab-adres gebruiken — **niet volledig geverifieerd** |

## 5. Beveiligingsbevindingen (met ernst en bewijs)

| ID | Ernst | Bevinding | Bewijs |
|---|---|---|---|
| SEC-01 | **Middel** | **Geen aparte Docker-netwerken**: alle media01-containers (incl. PostgreSQL) zitten in één `pixelpeak_default`. Opdracht vereist aparte netwerken voor app / authentik / postgres. | `docker network ls` toont slechts `pixelpeak_default` + standaard |
| SEC-02 | **Middel** | Minecraft bindt `0.0.0.0`/`::` (alle interfaces) i.p.v. labadres + TS-IP; afbakening steunt volledig op DOCKER-USER-regels die handmatig behouden moeten blijven; IPv6 heeft **geen** equivalente DROP-regels (ACL-console-check 10/12: testidentiteit was **toegelaten** → geen bewezen ACL-omzeiling, wel ontwerprisico: op het IPv6-pad is de Tailscale-ACL de enige poortwachter). | `docker ps` `-p` output; `ip6tables -S` zonder DOCKER-USER; `ss` toont `:::25565` |
| SEC-03 | **Middel** | Image-drift: **Authentik tag-only** (`:2026.8.5`), **Jellyfin `latest`-tag** in repository (wellite digester in compose), invite/adminapp lokale tags zonder pin. | `docker images` media01 |
| SEC-04 | **Laag** | Renderer `minedmap` draait permanent; opdracht vraagt dat de renderer buiten draait tijdens performancetest/verdediging (CPU-limieten niet verifieerbaar). | `docker ps` game01 |
| SEC-05 | **Laag** | Restanten/testrommel: `hello-world` images, vele `compose.yml.before-*`/`.bak`-kopieën (hygiëne; kunnen per ongeluk secrets bevatten — inhoud niet gelezen). | vindboom /opt/pixelpeak |
| SEC-06 | **Laag** | SSH overal open op 0.0.0.0:22 zonder extra host-firewall (geen `nft`/`iptables`外部-op edge01); key-only beleid verondersteld maar niet geverifieerd (`sshd_config` niet gelezen als niet-leesbaar voor student). | `ss -tln`, audit-uitdraai |
| SEC-07 | **Info** | Tailscale-visibility: `media01` wordt door edge01 als `tagged-devices` getoond, eigen tag niet zichtbaar in `tailscale status`; ACL/tags enkel verifieerbaar in de admin-console. | `tailscale status` edge01 |
| SEC-08 | **Info** | media01 `invite`/`adminapp` hebben geen healthcheck-status (geen `(healthy)`), map/minedmap idem op game01. | `docker ps` kolommen |

**Positief bevonden ✅:** digest-pinning traefik/minecraft/postgres/minedmap; geen DB-poort geopend; backends alleen op luid labadres en alleen edge01 via DROP-regels; Minecraft-hardening (whitelist enforce, online-mode, geen RCON, max 5, view-dist 6/sim 4); geen Traefik-dashboard-publicatie; /16-labmasker en adressen binnen het groepsblok; geen subnetrouter op de nodes.

## 6. Ontbrekende controles

1. **Tailscale ACL's** (MC-groep→25565 op `game01`-tag, DNS/Mgmt-regels) — alleen in admin-console.
2. **Authentik-configuratie**: pp-groepen, outpost/forward-auth flows, enrollment-invitations.
3. **Jellyfin via Traefik** endpoint-mapping en `knownNetworks` proxy-trust.
4. **Poortbindingen container→host niet via compose** geverifieerd (compose-bestanden media01 niet-leesbaar); Docker-netwerk-lidmaatschap per container ontbreekt.
5. **SSH-beleid** (`sshd_config`: root-login, keys, MFA) en firewall op de host op edge01.
6. **Bronnen/PVE**: CPU/RAM/schijf-budgetten van de Proxmox-host buiten bereik.
7. **IPv6-beleid**: afwezigheid van filtering kan in een labcontext aanvaardbaar worden verklaard, maar vereist vastlegging.
8. Fail2ban/auditlogging op SSH en healthchecks van invite/adminapp/map.

## 7. Aanbevolen vervolgstappen (niet uitgevoerd)

1. **Netwerksplitsing media01**: aparteCompose-netwerken voor `app`, `identity` en `db`; postgres enkel met authentik server+worker.
2. **Minecraft publicatie fixeren**: `10.20.27.143:25565` en `100.96.19.7:25565` als bindings (IPv6-bind uitzetten of ip6tables-DOCKER-USER-regels toevoegen).
3. **Pinning uniformeren**: Authentik op digest; Jellyfin image-ref van `latest` naar versie+digest; eigen images tag+digest-documentatie in repo.
4. **DOCKER-USER-regels reproduceerbaar maken** (sysinit systemd-unit of script in repo) en testmatrix PRX-02/03, VPN-02/03 hiermee automatiseren.
5. Renderer (minedmap) op `restart: "no"`/schedule zetten buiten testmomenten.
6. Oproonen: `hello-world`-images en verouderde `.bak`/`before-*`-bestanden archiveren in Git-docs en van de VM's verwijderen.
7. Vervolgcontroles uit §6 inplannen (Tailscale-admin-export, sshd_config-audit, PVE-metingen) en resultaten vastleggen in `docs/testing/acceptance-tests.md`.

## 8. Status per bevinding

### SEC-01 — Docker-netwerksplitsing media01
| Statusveld | Waarde |
|---|---|
| **Auditfase** | ✅ Afgerond (inventaris + afgeleide Compose-analyse, §7 van het migratieplan) |
| **Ontwerpfase** | ✅ Afgerond (doelarchitectuur, migratieplan F1/F2, rollback — `sec01-netwerk-migratieplan.md`) |
| **Implementatie** | ❌ Nog niet uitgevoerd |
| **Uitvoeringsstatus** | 🔒 Geblokkeerd in afwachting van: (1) read-only verificatie door de media01-VM-admin via `sec01-admin-verificatiechecklist.md`, en (2) expliciete toestemming van de projecteigenaar. |

### SEC-02 — Minecraft-bindingen & IPv6 (game01)
| Statusveld | Waarde |
|---|---|
| **Auditfase** | ✅ Afgerond — IPv6-ULA-pad (`fd7a:115c:a1e0::3337:1308:25565`) TCP-bereikbaar aangetoond. **ACL-correctie (10/12/2026, admin-console):** de testende identiteit `Jason_PC` is **lid** van `group:pixelpeak-minecraft-players` → geen bewezen ACL-omzeiling; restpunt is het structurele ontwerprisico (IPv6-pad passeert DOCKER-USER niet, ACL is daar de enige poortwachter) |
| **Ontwerpfase** | ✅ Afgerond — `sec02-minecraft-binding-ipv6-plan.md` (definitieve §4 instructie: twee expliciete IPv4-binds + validatie V1–V7 + §5.1 negatieve-testmethode + rollback) |
| **Implementatie** | ❌ Nog niet uitgevoerd |
| **Uitvoeringsstatus** | 🔒 Wacht op expliciete toestemming (1× containerrecreatie ±30–60 s, lege servermoment) |

Overige bevindingen (SEC-03 t/m SEC-08): uitsluitend geauditeerd; geen ontwerp- of implementatiewerk gestart.

---
*Geheimen (`.env`, `.env.backup`, certs) werden niet gelezen. Deze audit wijzigde niets aan de infrastructuur.*

> **Statusupdate - 11 december 2026:** Dit document beschrijft de
> oorspronkelijke audit of migratieplanning. De Docker-netwerksegmentatie
> en specifieke Minecraft-poortbindings zijn inmiddels uitgevoerd.
> Zie het procesdossier en de actuele installatiehandleiding.
> De volledige functionele acceptatietesten staan afzonderlijk geregistreerd.
