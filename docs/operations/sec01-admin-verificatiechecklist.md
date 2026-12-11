# SEC-01 — Verificatiechecklist voor de VM-admin (media01, root)

Doel: rechtstreeks bevestigen wat de student read-only alleen kon afleiden uit
`pixelpeak-audit`. **Uitsluitend lezen. Wijzigen en `docker compose up/down/restart` zijn verboden.**

Regels voor deze controle:
- Geen `cat compose.yml` en geen `docker compose config` (interpolatie kan secretwaarden tonen).
- Geen `.env`/`.env.backup` inlezen (die bevatten alleen waarden).
- Toon nooit de waarde van environment-keys; alleen de key-namen.
- Bewaar de output in `docs/testing/` — geen ruwe regellijnen delen die per ongeluk `KEY=waarde` bevatten.

## 1. Veilige controle-opdrachten (root, media01)

```bash
cd /opt/pixelpeak

# 1.1 Actief project + bestand (read-only labels, geen config-interpolatie):
docker inspect pixelpeak-jellyfin \
  -f '{{index .Config.Labels "com.docker.compose.project"}} | {{index .Config.Labels "com.docker.compose.project.config_files"}} | {{index .Config.Labels "com.docker.compose.project.working_dir"}}'
ls -l /opt/pixelpeak/compose.yml

# 1.2 Structuur van compose.yml: structuur + image/ports/volumes/depends_on/restart/healthcheck/
#     netwerken. Env-regels worden afgekapt vóór de waarde (alleen KEY: <hidden>).
awk '
/^[^[:space:]#]/ { print NR": "$0; next }
/^[^ ]/ { next }
/^  [^ #][^:]*: ?$/ { print NR": "$0; next }
/^ {4}[a-z_]+: ?$/ { print NR": "$0; next }
/^ *(image|ports|volumes|depends_on|restart|healthcheck|internal|aliases|container_name|hostname|env_file):/ { print NR": "$0; next }
/^ *-* *[A-Z][A-Z0-9_]*(:|=)/ { key=$0; sub(/[:=].*/,"",key); sub(/^ *- */,"",key); print NR": "key": <hidden>"; next }
' compose.yml

# 1.3 Netwerkdeclaraties (alleen structuur — internals hebben geen geheime content):
sed -n '/^networks:/,/^[^ ]/p' compose.yml

# 1.4 Live-netwerktoestand ter referentie (geen wijziging):
docker network ls
docker network inspect pixelpeak_default -f '{{range .Containers}}{{.Name}} {{end}}'
echo
# 1.5 Image-referenties zoals gedeclareerd (geen interpolatie van env):
grep -nE 'image:' compose.yml
```

Toelichting 1.2: de awk-filter toont top-level sleutels, service-/netwerknamen, service-attributen en de regels voor `image`/`ports`/`volumes`/`depends_on`/`restart`/`healthcheck`/`internal`/`aliases`/`env_file`. Elke regel die op een env-KEY lijkt (`KEY:` of `- KEY=`), wordt afgekapt tot `KEY: <hidden>`. **Controleer de output éénmaal visueel vóór deling**; Lijstregels onder `ports:`/`volumes:` bevatten per definitie geen secrets, maar de filter is een vangnet, geen garantie — pas de patronen aan als de opmaak van het bestand daar aanleiding toe geeft.

## 2. Bevestigingstabel — afgeleid vs. rechtstreeks bevestigd

| # | Item | Afgeleid door student | Rechtstreeks bevestigd (admin vult in) |
|---|---|---|---|
| 1 | Compose-projectnaam | `pixelpeak` | …… |
| 2 | Actief bestand | `/opt/pixelpeak/compose.yml` (600 root, 3179 B, mt 2026-12-09 13:54) | …… |
| 3 | Servicesleutels | `postgresql`, `server`, `worker` (index `-1` = geen `name:`-override); jellyfin/adminapp/invite zonder index → `container_name`/`name:`-override | …… |
| 4 | Image-referenties | postgres `@sha256:aa6cb33c…` (gepind), jellyfin `@sha256:fea863d0…` (gepind), `ghcr.io/goauthentik/server:2026.8.5` (ongepind), `pixelpeak-adminapp:1.0.0`, `pixelpeak-invite:1.0.0` (lokaal gebouwd) | …… |
| 5 | Poortbindingen | 10.20.27.142: 8096→8096, 8081→8080, 8082→80; 100.101.10.36: 9000→9000, 9443→9443; worker + postgres niet gepubliceerd | …… |
| 6 | Volumes/mounts | niet afleidbaar; verdachte doelen: `./jellyfin/{config,cache,media,certs}`, `./data`, `./certs`, `./custom-templates`, pg-data (pad onbekend) | …… |
| 7 | Netwerkdeclaraties | slechts impliciet `default` → `pixelpeak_default`; geen bewijs van extra netwerken | …… |
| 8 | Netwerkaliassen | niet afleidbaar (verwacht: geen expliciete) | …… |
| 9 | depends_on | niet afleidbaar (Authentik-voorbeeld gebruikt gewoonlijk `condition: service_healthy` richting postgres) | …… |
| 10 | Restart-beleid | niet afleidbaar (uptime 3–5 dagen na host-boot → vermoedelijk `unless-stopped` of `always`) | …… |
| 11 | Healthchecks | aanwezig voor postgresql, jellyfin, server, worker (STATUS `(healthy)`); afwezig voor adminapp, invite — commando's onbekend | …… |
| 12 | Env-key-namen | niet afleidbaar; verwacht volgens officiële Authentik-compose: `POSTGRES_*`, `AUTHENTIK_SECRET_KEY`, `AUTHENTIK_POSTGRESQL__*`, `AUTHENTIK_ERROR_REPORTING__ENABLED` | …… |
| 13 | PG-bereikbaarheid server/worker | via interne DNS op `pixelpeak_default` (alias `postgresql` of `pixelpeak-postgresql-1`); postgres publiceert geen host-poort | waarde `POSTGRES_HOST`: …… |
| 14 | `internal: true` | nog nergens van toepassing (db-netwerk bestaat nog niet) | …… |

## 3. Wat de admin NIET hoeft te controleren
- Inhoud van `.env` / `.env.backup` — nooit nodig voor dit onderzoek.
- Traefik-routing — reeds gemeten op edge01: backends = host-poorten, ongevoelig voor de netwerkindeling.
- De `compose.yml.before-*`-kopieën — wel bevestigen dat vóór migratiefase F1 een verse `compose.yml.before-network-split` wordt gemaakt.

## 4. Impact op het plan
Worden rij 1/3/7/13 bevestigd zoals afgeleid, dan blijft §3–§5 van `sec01-netwerk-migratieplan.md` onveranderd uitvoerbaar. Afwijkingen in service namen, extra netwerken of expliciete aliassen vergen slechts een herbewerking van de netwerken-blokken in §3.

> **Statusupdate - 11 december 2026:** Dit document beschrijft de
> oorspronkelijke audit of migratieplanning. De Docker-netwerksegmentatie
> en specifieke Minecraft-poortbindings zijn inmiddels uitgevoerd.
> Zie het procesdossier en de actuele installatiehandleiding.
> De volledige functionele acceptatietesten staan afzonderlijk geregistreerd.
