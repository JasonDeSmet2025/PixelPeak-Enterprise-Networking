# SEC-02 — Uitvoeringsinstructie VM-admin (game01, root)

> Instructie gegenereerd 2026-12-10 · blokken gecontroleerd door de audit-agent.
> Enige wijziging: de Minecraft-portregel in `/opt/pixelpeak/compose.yml`.
> Geen firewallwijzigingen, geen andere services, geen reboot, geen andere configuratiewijzigingen.

## Voorwaarden
1. Alleen de VM-admin voert dit uit, als root, op game01.
2. Geen andere services of firewallregels aanpassen.
3. Bij elke `STOP:`-uitvoer of onverwachte uitvoer: stoppen en rollback (hieronder).
4. Na uitvoering de VOLLEDIGE uitvoer van stap 8 terugbezorgen naar Jason.
5. Geen reboot. Geen wijzigingen buiten dit blok.

## Pre-check (read-only, mag ook via de student-user)
```bash
ip -4 addr show ens18 | grep -c "10.20.27.143"          # verwacht 1
ip -4 addr show tailscale0 | grep -c "100.96.19.7"      # verwacht 1
pgrep -x tailscaled >/dev/null && echo up || echo DOWN  # verwacht up
```
(Zojuist read-only bevestigd door de audit-agent: alle drie OK. Bij afwijking: STOP, niet uitvoeren — de binding zou anders bij containerstart falen.)

## Uitvoeringsblok (root, game01)
```bash
set -euo pipefail
cd /opt/pixelpeak

# 1. Stop als de backup al bestaat
if [ -e compose.yml.before-sec02-bind ]; then
  echo "STOP: compose.yml.before-sec02-bind bestaat al — niet uitgevoerd."
  exit 1
fi

# 2. Stop als de oude Minecraft-portregel niet exact één keer voorkomt
OLD_COUNT=$(grep -c '^      - "25565:25565/tcp"$' compose.yml || true)
if [ "$OLD_COUNT" -ne 1 ]; then
  echo "STOP: oude portregel komt $OLD_COUNT keer voor (verwacht 1) — niets gewijzigd."
  exit 1
fi

# 3. Backup (pas nu)
cp -a compose.yml compose.yml.before-sec02-bind

# 4. Vervang uitsluitend die ene regel
sed -i 's|^      - "25565:25565/tcp"$|      - "10.20.27.143:25565:25565/tcp"\n      - "100.96.19.7:25565:25565/tcp"|' compose.yml

# 5. Verifieer de edit — elke afwijking stopt vóór elke Docker-actie
LAN_COUNT=$(grep -c '^      - "10.20.27.143:25565:25565/tcp"$' compose.yml || true)
TS_COUNT=$(grep -c '^      - "100.96.19.7:25565:25565/tcp"$' compose.yml || true)
OLD_LEFT=$(grep -c '^      - "25565:25565/tcp"$' compose.yml || true)
MV_COUNT=$(grep -c '^      - "10.20.27.143:8080:80"$' compose.yml || true)
if [ "$LAN_COUNT" -ne 1 ] || [ "$TS_COUNT" -ne 1 ] || [ "$OLD_LEFT" -ne 0 ] || [ "$MV_COUNT" -ne 1 ]; then
  echo "STOP: onverwachte edit (LAN=$LAN_COUNT TS=$TS_COUNT OLD=$OLD_LEFT MAPVIEWER=$MV_COUNT — verwacht 1 1 0 1)."
  echo "Rollback: cp -a compose.yml.before-sec02-bind compose.yml"
  exit 1
fi

# 6. Syntaxcheck (toont geen secrets)
docker compose config --services

# 7. Recreateer uitsluitend minecraft
docker compose up -d minecraft

# 8. Rapportage (alleen uitvoer; beoordeel zelf)
echo '--- docker port pixelpeak-minecraft'
docker port pixelpeak-minecraft
echo '--- ss -tlnp | grep 25565'
ss -tlnp | grep 25565 || echo 'GEEN 25565-luisteraar gevonden — controleren of de container up is'
echo '--- iptables -L DOCKER-USER -n -v'
iptables -L DOCKER-USER -n -v
echo '--- ip6tables -L DOCKER-USER -n -v'
ip6tables -L DOCKER-USER -n -v
```

## Verwachte uitkomst stap 8
- `docker port`: precies `10.20.27.143:25565->25565/tcp` en `100.96.19.7:25565->25565/tcp`.
- `ss -tlnp`: listeners op uitsluitend die twee adressen; **geen** `0.0.0.0:25565`, **geen** `[::]:25565`.
- `iptables -L DOCKER-USER`: identiek aan voorheen (4× 25565-regels + catch-all DROP + 8080-regels, ongewijzigd).
- `ip6tables -L DOCKER-USER`: ongewijzigd (alleen de Docker-aanwezigheidsregels).
- Recreatie kost ±30–60 s (alleen minecraft; map-viewer en minedmap blijven draaien).

## Rollback
- STOP vóór stap 7: `cp -a compose.yml.before-sec02-bind compose.yml` (geen Docker-actie nodig — container is nog niet gerecreëerd).
- Fout tijdens/na stap 7 of verkeerde stap-8-uitkomst:
  ```bash
  cd /opt/pixelpeak && cp -a compose.yml.before-sec02-bind compose.yml && docker compose up -d minecraft
  ```
- Firewalls worden nooit aangeraakt, ook niet in rollback.

## Na uitvoering
- Volledige stap-8-uitvoer terug naar Jason, daarna verwerking in `sec02-minecraft-binding-ipv6-plan.md` en `pixelpeak-audit-report.md` door de audit-agent.
- Validatietesten V1–V7 (uit §5 van het plan) worden door de audit-agent read-only uitgevoerd.
- Reboot is een aparte, later af te stemmen test (V6) — nu niet.

> **Statusupdate - 11 december 2026:** Dit document beschrijft de
> oorspronkelijke audit of migratieplanning. De Docker-netwerksegmentatie
> en specifieke Minecraft-poortbindings zijn inmiddels uitgevoerd.
> Zie het procesdossier en de actuele installatiehandleiding.
> De volledige functionele acceptatietesten staan afzonderlijk geregistreerd.
