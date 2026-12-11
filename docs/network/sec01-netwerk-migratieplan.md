# SEC-01 — Wijzigingsplan Docker-netwerkarchitectuur media01

**Datum:** 2026-12-10 · **Status:** ONLY proposal — nothing has been changed
**Scope:** media01 · Based on assignment §5.3 · Method: read-only inspection

---

## 1. Current situation (verified read-only)

### 1.1 Networks
| Network | Driver | State | Usage |
|---|---|---|---|
| `pixelpeak_default` (br-8b7db5062c03, 172.18.0.0/16) | bridge | UP | **All 6 containers** |
| `bridge` (docker0, 172.17.0.0/16) | bridge | **DOWN** (linkdown) | Empty — no containers |
| `host` / `none` | — | — | Driver standard, unused |

Evidence: `docker network ls` in the audit; 6 `veth*` interfaces on `br-8b7db5062c03`; route `172.18.0.0/16 dev br-8b7db5062c03` active, `172.17.0.0/16 … linkdown`.

### 1.2 Connections per container (all: only `pixelpeak_default`)
| Container | Currently published | Dependencies via user-defined network |
|---|---|---|
| pixelpeak-server-1 (Authentik) | 100.101.10.36:9000, :9443 | → postgresql (DB), → worker (indirect via DB) |
| pixelpeak-worker-1 | none | → postgresql (DB) |
| pixelpeak-postgresql-1 | **none** | None outgoing; incoming: authentik server+worker (via compose service DNS) |
| pixelpeak-jellyfin | 10.20.27.142:8096 | None known (config/data via volumes) |
| pixelpeak-adminapp | 10.20.27.142:8081 | **Geen** (broncode-audit: alleen inkomende HTTP + forward-auth-headers) |
| pixelpeak-invite | 10.20.27.142:8082 | **Geen** (statische nginx-pagina, geen fetch/API/DB) |

### 1.3 How Traefik reaches the backends (edge01 dynamic config, read-only)
The only backend URLs in `traefik/dynamic/*.yml`:
```
http://100.101.10.36:9000   (Authentik via Tailscale-IP)
http://10.20.27.142:8096    (Jellyfin)
http://10.20.27.142:8081    (adminapp)
http://10.20.27.142:8082    (invite)
http://10.20.27.143:8080    (map-viewer game01)
```
→ **Traefik does NOT use Docker networks or container IPs** — everything runs via **published host ports** (lab IP or TS IP), followed by DNAT to the container. Consequence: changing the container network is **irrelevant for Traefik** as long as the published bindings remain unchanged.

### 1.4 DOCKER-USER firewall
All rules match on `--ctorigdst 10.20.27.142 --ctorigdstport 8096/8081/8082` (+ edge01 /32) — so at the **host boundary**, not in the bridge. **Network splitting does not affect these rules.** (Note: there is no DOCKER-USER rule for 9000/9443 on the TS-IP; per the assignment, this is intentionally TS/ACL-protected.)

### 1.5 Compose files
The single root-owned `/opt/pixelpeak/compose.yml` (mode 600, unreadable for student — **not read**) manages all 6 services. That also means: network membership per service can only be verified/adjusted by root (or an extension of the audit script with `docker network inspect`).

---

## 2. Target situation (assignment §5.3)

| Network | Properties | Members |
|---|---|---|
| `pixelpeak-app` | bridge | jellyfin, adminapp, invite |
| `pixelpeak-identity` | bridge | authentik server, authentik worker |
| `pixelpeak-db` | bridge, **`internal: true`** | authentik server, authentik worker, postgresql |

Targeted container connections (minimum necessary):
- server → postgresql:5432 via `pixelpeak-db` (compose service DNS continues to work)
- worker → postgresql:5432 via `pixelpeak-db`
- server ↔ worker: no direct connection needed (coordinate via DB/cache); both stay together on `identity` + `db` so nothing breaks if the image does check direct reachability
- jellyfin/adminapp/invite: niets container-tot-container nodig (R3 geverifieerd via broncode 2026-12-10)
- postgresql: no internet or LAN exit thanks to `internal: true` (bonus hardening SEC-01/PRX-03)

Outward (published ports) **remains exactly the same** → Traefik and DOCKER-USER unaffected.

---

## 3. Proposed changes (exact, not executed)

Only one file: `/opt/pixelpeak/compose.yml` (root; performed by the VM admin). Back up first under the existing convention, e.g. `compose.yml.before-network-split`.

```yaml
networks:
  app:
    name: pixelpeak-app
  identity:
    name: pixelpeak-identity
  db:
    name: pixelpeak-db
    internal: true

services:
  jellyfin:
    networks: [app]
    # remaining unchanged (bindings, volumes, image @digest)
  adminapp:
    networks: [app]
  invite:
    networks: [app]
  server:
    networks: [identity, db]
  worker:
    networks: [identity, db]
  postgresql:
    networks: [db]
```

Points of attention in the actual file:
- If a service still has the (old) implicit default network, explicitly remove it so nothing remains in `pixelpeak_default`.
- Geverifieerd (R3): adminapp/invite gebruiken géén Postgres of Authentik-API → geen extra netwerken nodig; `[app]` is minimaal en correct.
- Published ports are always host-side; no changes needed there.
- No changes to image references, env, volumes, healthchecks.

---

## 4. Downtime, risks, dependencies

### Downtime (expectation)
| Phase | What is restarted | Impact | Duration |
|---|---|---|---|
| F1: jellyfin/invite/adminapp | 3 app containers | Web apps via Traefik are briefly down (connection refused); **Jellyfin interrupts active streams/re-encoding** | ±15–30 s per container |
| F2: authentik server+worker+postgres | identity stack | **SSO down**: sessions remain valid (in DB), but no logins/forward-auth renewals; no admin UI during window | server ±30–60 s; postgres ±5–10 s |

Total realistic maintenance window: **10 minutes** (including verification), in a time without streams/lessons.

### Risks
| ID | Risk | Kans/Impact | Mitigation |
|---|---|---|---|
| R1 | Typo in compose → service won't come up | M/M | Before activating: validation with `docker compose config --quiet` (note: output of `config` without secrets just for checking exit code, as per task rules); start with `--no-recreate` per service where possible |
| R2 | Postgres recreation with wrong network → Authentik errors on startup | L/M | Do this in 1 pass (server, worker, postgres together) so DNS immediately resolves; verify postgres healthy before restarting server |
| R3 | ~~Onbekende afhankelijkheid adminapp/invite~~ **Opgelost 2026-12-10 (read-only broncode-audit)**: `adminapp/app.py` = pure stdlib HTTP-server die enkel `X-authentik-*`-headers *leest* (aangeleverd door Traefik forward-auth) — nul uitgaande verbindingen, geen DB-driver, geen env-gebruik. `invite` = plain `nginx:1.29-alpine` met één statische `index.html` (enkel client-side `URLSearchParams`; geen fetch/API/DB). Geen van beide heeft Postgres of directe Authentik-verbinding nodig. | — | Geen mitigatie nodig; beide blijven alleen in `pixelpeak-app` |
| R4 | Old connections in `pixelpeak_default` remain "stuck" (compose removes network when last container is detached) | L/L | Expected cleanup moment: network automatically disappears after `up -d`; verify with `docker network ls` |
| R5 | DOCKER-USER rules are manual (not persistent) — risk of loss during maintenance window (e.g. reboot) | M/H | Check with `iptables -S DOCKER-USER` **after** each maintenance action; structure see recommendation §7.4 of the audit |
| R6 | Jellyfin `knownNetworks`/proxy trust via Traefik | L | No IP changes (host bindings remain) → no impact |

### Dependencies
- Root access to media01 (student cannot read/write `compose.yml`) — action is for the VM admin or via extended maintenance rights.
- No external dependencies between edge01/game01; Traefik needs no changes.
- No effect on the IP/TLS certificate situation.

---

## 5. Migration plan (steps, to be executed later with permission)

**Preparation (T-0, read-only)**
1. Backup: `cp compose.yml compose.yml.before-network-split` (root, chmod 600).
2. ~~Admin verifies R3~~ **Already complete** (source audit 2026-12-10: no DB/API dependencies in adminapp/invite). Optionally still check env key **names** via compose file for confirmation.
3. Baseline registration: `docker network ls`, `docker ps` (short IDs), current `docker inspect -f '{{json .NetworkSettings.Networks}}'` per container → in `docs/testing/`.
4. Snapshot DOCKER-USER: `iptables-save DOCKER-USER` (note: without ruleset content in Git if sensitive — store count + hash).

**Phase 1 — app layer (low risk)**
5. Edit compose: add `networks:` app/identity/db + choose app services to `networks: [app]`.
6. Validate: `docker compose config --quiet` (only exit code).
7. `docker compose up -d jellyfin adminapp invite` (only these three are recreated).
8. Verify: containers healthy; from edge01 `curl -m 3 http://10.20.27.142:8096/ -o /dev/null -w '%{http_code}'` (expect same code as current situation); via Traefik: call the 3 public hostnames; from PC: streaming still works on Jellyfin.

**Phase 2 — identity + db (SSO window)**
9. Choose quiet moment; announce ±10 minutes SSO disturbance.
10. Edit compose: server/worker → `networks: [identity, db]`, postgresql → `networks: [db]`.
11. Validate: `docker compose config --quiet`.
12. `docker compose up -d` (compose recreates server, worker, postgres onto the new networks).
13. Verify in this order: postgres healthy → within pixelpeak-db, server healthy (can reach DB), worker healthy → via edge01 Traefik → Authentik login page reachable → test login via forward-auth on 1 protected app (adminapp) → external invitation flow remains just apps.

**Completion (T+1)**
14. Confirm `pixelpeak_default` is gone (`docker network ls`); otherwise: `docker network rm` after confirming no members (only if empty).
15. Re-run `sudo /usr/local/sbin/pixelpeak-audit` on media01 and update audit report §3/§5 (SEC-01 → resolved).
16. Record result in `docs/testing/acceptance-tests.md` (test ID for §5.3 network split).

### Rollback plan
- Per phase: restore `compose.yml.before-network-split` and `docker compose up -d` (recreates all services back onto `pixelpeak_default` — compose reattaches to default network when networks are removed).
- Expected rollback time: ±2 minutes + verification; no data loss (volumes untouched).
- If postgres is unhealthy after rollback: do not delete volumes; first `docker compose logs postgresql`, restart postgres in the old network.
- Rollback test before F2: not possible on production data; instead perform full rollback drill in a test window (same steps with original compose).

---

## 6. Unresolved (blocking for execution, not for design)

1. ~~R3 dependency check~~ **Verifieerdbaar gesteld**: broncode-audit (2026-12-10) toont aan dat adminapp/invite geen DB/API-afhankelijkheden hebben. Restpunt: env-key **namen** in de root-compose (niet leesbaar voor student) — puur ter bevestiging, geen blok voor uitvoering.
2. ~~Compose service names~~ **Gedeeltelijk opgelost** — zie §7: namen afgeleid uit container-naamgeving. Rest voor admin: exacte `services:`/`networks:`-blokken, volumes, restart, env-key-namen.
3. Whether the assignment checks for `internal: true` (recommended and accepted as a plus point; no downside for these services).

---

## 7. Compose-inventaris (afgeleid uit audits, 2026-12-10)

De root-compose `/opt/pixelpeak/compose.yml` (600 root) is niet leesbaar voor student en mag niet via sudo worden omzeild (`sudo -l`: uitsluitend `pixelpeak-audit`). Onderstaande is afgeleid uit door `pixelpeak-audit` getoonde data; niet-afleidbare items zijn gemarkeerd als **admin-verificatie**.

### 7.1 Zeker afleidbaar
| Item | Waarde | Bewijs |
|---|---|---|
| Compose-projectnaam | `pixelpeak` | netwerk `pixelpeak_default` + naampatroon `<project>-<service>-<index>` |
| Actief bestand | `/opt/pixelpeak/compose.yml` (3179 B, 2026-12-09 13:54) | enige actieve compose; `.before-*` = back-ups vorige wijzigingen |
| Clip netwerknamen | `<project>_<netwerk>` → project blijft `pixelpeak` (`-p` niet in gebruik) | bestaand `pixelpeak_default` volgt dit patroon |

### 7.2 Servicenames (afgeleid)
| Container | Service | Redenering |
|---|---|---|
| `pixelpeak-postgresql-1` | **`postgresql`** | `-1`-index → geen `name:`-override |
| `pixelpeak-server-1` | **`server`** | idem |
| `pixelpeak-worker-1` | **`worker`** | idem |
| `pixelpeak-jellyfin` | onbekend (geen index) | `name:`-override of latere toevoeging — admin bevestigt |
| `pixelpeak-adminapp` | idem | idem |
| `pixelpeak-invite` | idem | idem |

### 7.3 PG-bereikbaarheid server/worker (vraag 5)
`server-1` en `worker-1` zijn `(healthy)`, en postgres heeft **geen** gepubliceerde poort (alleen `5432/tcp` intern) → de enige manier waarop Authentik healthyl kan zijn, is via een Docker-internal DNS-naam op `pixelpeak_default`: service-alias `postgresql` of container-naam `pixelpeak-postgresql-1`. Beide namen blijven resolveren zodra server+worker+postgresql gezamenlijk op `pixelpeak-db` staan → **netwerkverdeling breekt de DB-connectiviteit niet**. Exacte POSTGRES_HOST-waarde: admin-verificatie (geen secret-waarden nodig).

### 7.4 Healthchecks (afgeleid uit STATUS)
`postgresql-1`, `jellyfin`, `server-1`, `worker-1` = `(healthy)` → healthchecks gedefinieerd. `adminapp`/`invite` = alleen `Up` → geen healthcheck.

### 7.5 Beeldreferenties (uit audit 2026-12-10)
- postgres: container-ref = `postgres@sha256:aa6cb33c…` → digest-pin actief in compose
- jellyfin: `jellyfin/jellyfin@sha256:fea863d0…` → digest-pin actief
- authentik server/worker: `ghcr.io/goauthentik/server:2026.8.5` **zonder** digest → geen pin (SEC-02 blijft open)
- adminapp/invite: lokaalgebouwd `pixelpeak-*:1.0.0` (geen registry-pin nodig)

### 7.6 Poortbindingen (uit audit)
`:8096→8096`, `:8081→8080`, `:8082→80` op 10.20.27.142; `100.101.10.36:9000→9000` + `:9443→9443` (Authentik server); worker en postgres: geen publicaties. Alle bindingen blijven ongewijzigd door de verdeling → DOCKER-USER-regels (matchen op HOST-ip:port) blijven geldig.

### 7.7 NIET afleidbaar — admin-verificatie
Volumes/bronpaden, restart policies, env-key-namen, expliciete netwerkaliassen, `depends_on`-guards, healthcheck-commando's, inhoud `services:`/`networks:`-blokken.

> **Statusupdate - 11 december 2026:** Dit document beschrijft de
> oorspronkelijke audit of migratieplanning. De Docker-netwerksegmentatie
> en specifieke Minecraft-poortbindings zijn inmiddels uitgevoerd.
> Zie het procesdossier en de actuele installatiehandleiding.
> De volledige functionele acceptatietesten staan afzonderlijk geregistreerd.
