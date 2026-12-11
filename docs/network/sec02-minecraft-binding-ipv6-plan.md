# SEC-02 — Wijzigingsplan Minecraft-poortbindingen & IPv6-beveiliging game01

**Datum:** 2026-12-10 · **Status:** ONLY proposal — niets gewijzigd
**Scope:** game01 · Read-only analyse · Er is géén toestemming voor implementatie

---

## 1. Huidige toestand (rechtstreeks bevestigd, 2026-12-10)

### 1.1 Adressering en routes
| Interface | Adres | Opmerking |
|---|---|---|
| ens18 (LAN) | `10.20.27.143/16` + `fe80::…/64` (link-local) | **Geen** globale IPv6-op-LAN (geen GUA/ULA) → IPv6-bereikbaarheid via LAN bestaat niet |
| tailscale0 | `100.96.19.7/32` + ULA `fd7a:115c:a1e0::3337:1308/128` | Tailscale IPv6 (ULA) is **ingeschakeld** |
| br-b17648e84dde | `172.18.0.1/16` | `pixelpeak_default` — enige Docker-netwerk |
| docker0 | `172.17.0.1/16` | unused (NO-CARRIER) |

IPv4 default route: via `10.20.0.1` (geen subnetrouter op de node ✅).

### 1.2 Publicaties (bevestigd via `docker ps` + leesbaar compose.yml)
`/opt/pixelpeak/compose.yml` is op game01 **world-readable** (in tegenstelling tot media01) — de bind is dus rechtstreeks bevestigd, niet afgeleid:

- `minecraft` (itzg/minecraft-server, digest-gepind, healthy, whitelist enforced, geen RCON):
  `ports: - "25565:25565/tcp"` → **bindt both `0.0.0.0:25565` én `[::]:25565`** (docker-proxy ×2, bevestigd in `ss`).
- `map-viewer`: `10.20.27.143:8080:80` → correct adres-gebonden (voorbeeld van de goede praktijk).
- `minedmap`: geen poort (render-only) ✅.

### 1.3 Firewall
**IPv4 `DOCKER-USER`** (aanwezig en correct opgebouwd):
1. ESTABLISHED→25565 ACCEPT
2. `-s 10.20.0.0/16` → 10.20.27.143:25565 ACCEPT (LAN-pad ✅)
3. `-i tailscale0` → 100.96.19.7:25565 ACCEPT (Tailscale-pad ✅)
4. overig → 25565 **DROP** ✅

**IPv6 (`ip6tables -S` via audit)**: **geen** DOCKER-USER-keten, INPUT/FORWARD-beleid **ACCEPT**; alleen Tailscale-eigen `ts-input`/`ts-forward` (die al het verkeer van `tailscale0` onbeperkt toelaten). Er bestaat **geen** IPv6-equivalent van de DROP-regel.

### 1.4 🔴 Aangetoond: IPv6-ULA-pad is TCP-bereikbaar (CORRECTIE op eerdere conclusie)
Actieve test vanuit deze Windows-werkplek (tailnet-identiteit `Jason_PC` / gebruiker "Jason"):

```
Test-NetConnection fd7a:115c:a1e0::3337:1308 -Port 25565  →  True (TCP verbinding opgebouwd)
```

> ✅ **CORRECTIE VERWERKT (2026-12-10, gecontroleerd in de Tailscale admin-console):** `JasonDeSmet2025@github` (werkplekidentiteit `Jason_PC`) **is** lid van `group:pixelpeak-minecraft-players`, en die groep heeft TCP/25565-toegang tot `tag:game`. De eerdere succesvolle IPv6-test valt dus **binnen** de bedoelde ACL-toelating en bewijst **geen** ACL-omzeiling door een niet-toegestane identiteit.

Verklaring: de docker-proxy luistert op `[::]:25565` (alle interfaces, ook tailscale0). Verkeer naar een lokaal ULA-adres gaat via de **INPUT**-keten, waar géén filtering op poort 25565 bestaat (policies ACCEPT + `ts-input -i tailscale0 -j ACCEPT`). De DOCKER-USER-ketens (FORWARD) worden voor deze route dus niet gepasseerd. **Elk tailnet-apparaat dat naar deze ULA kan routeren, bereikt Minecraft op TCP-niveau**, ongeacht de MC-ACL-groep.

> Mitigerend: `ENFORCE_WHITELIST` + `ONLINE_MODE` zijn aan — speltoegang blijft Minecraft-soft-gated. Netwerk-expositie is echter breder dan §5-vereisten en dan de DOCKER-USER-opzet veronderstelt.

---

## 2. Beveiligingsrisico's (ernst + bewijs)

| ID | Ernst | Risico | Bewijs |
|---|---|---|---|
| **R1** | **Middel → Laag/Middel (ontwerprisico, bevestigd)** | IPv6-ULA `fd7a:115c:a1e0::3337:1308:25565`: TCP-bereikbaarheid aangetoond. ACL-check (admin-console, 2026-12-10): testende identiteit is **toegelaten** (groepslid `pixelpeak-minecraft-players` → TCP 25565 naar `tag:game`) → géén bewezen ACL-omzeiling. Het ontwerprisico blijft: het IPv6-pad passeert de DOCKER-USER-opzet structureel niet (INPUT i.p.v. FORWARD) en de Tailscale-ACL is de **enige** poortwachter op dit pad. Een ACL-foutwijziging of een nieuw tailnet-lid dat per ongeluk in de MC-groep komt, exposeert meteen via IPv6 zonder IPv4-vangrail. | TCP-test True door toegestane identiteit; `ip6tables -S` zonder 25565-filtering; `ss` toont `[::]:25565`; ACL-console-bevestiging |
| **R2** | **Middel (toekomst)** | Wordt op ens18 ooit een globaal IPv6-adres uitgereikt (SLAAC/GUA), dan zijn 25565 èn de SSH `[::]`-listener onmiddellijk LAN-breed IPv6-geëxposeerd zonder enige filtering. | ens18 nu alleen link-local; FORWARD-beleid ACCEPT; geen IPv6 DOCKER-USER |
| **R3** | **Laag** | `0.0.0.0`-binding: de afdwinging van de limited exposure hangt uitsluitend af van de handmatig aanwezige DOCKER-USER-regels; na `docker compose up` met gewiste ketens valt alles open (bekend persistentie-item uit audit §4). | compose `ports: "25565:25565/tcp"`; audit-script toont geen persistentie-unit |
| **R4** | **Info** | SSH luistert op `[::]:22` zonder IPv6-filter — dezelfde categorie als R2 (aangescherpt, buiten SEC-02-scope). | `ss` |

**Goed nieuws ✅:** beide vereiste IPv4-paden zijn al correct opgezet en werken; whitelist/online-mode-hardening aanwezig; map-viewer toont de reeds correcte bind-wijze; geen RCON.

---

## 3. Gewenste toestand

1. Minecraft aan **twee expliciete IPv4-adressen** binden — precies de twee vereiste paden:
   - LAN: `10.20.27.143:25565`
   - Tailscale: `100.96.19.7:25565`
2. Daarmee verdwijnt de `[::]:25565`-listener **automatisch** (docker-proxy bindt uitsluitend de opgegeven IPv4-adressen) → R1 en R2 opgelost aan de bron, zonder bijkomende IPv6-firewallregels te moeten onderhouden.
3. IPv4-DOCKER-USER-regels blijven als tweede laag (bron-beperking binnen `/16` en tailnet-richting).
4. (Aanbevolen, verdediging-in-diepte) IPv6-default-deny voor container-bereik op INPUT: `ip6tables -I INPUT -i tailscale0 -p tcp -m multiport --dports 25565 -j DROP` vóór `ts-input` — alleen nodig als een latere publicatie per ongeluk weer `[::]` bindt. Niet strikt vereist indien punt 1 wordt uitgevoerd.
5. Toegangsadres-documentatie voor spelers: LAN → `10.20.27.143:25565`, Tailscale → `100.96.19.7:25565`. (Minecraft promoot zelf beide; clients gebruiken A/AAAA — een LAN-AAAA-record bestaat niet, en de Tailscale-ULA blijft bereikbaar zoals nu → zie validatiepunt V4 in §5.)

> **Overwogen alternatieven (niet gekozen):**
> - *Alleen ip6tables DROP toevoegen*: sluit R1, maar laat `:::25565`-listener + afhankelijkheid van extra persistente regels staan. Zwakker dan bron-aanpak.
> - *Tailscale `--accept-routes`/ACL-wijziging of IPv6-uitschakelen in de tailnet*: raakt het héle tailnet (andere VM's, Mgmt) — niet-gefocust en buiten deze scope; ACL-correctie hoort bij de Tailscale-console-beheerder (SEC-07).
> - `userland-proxy: false` in dockerd: wereldwijd effect, vereist herstart van alle containers — onnodig.

---

## 3bis. Geverifieerde aannames (read-only, 10/12/2026)

| Stelling | Verificatie | Resultaat |
|---|---|---|
| `10.20.27.143` is bindbaar op game01 | Python socket-bindtest op vrije poort 39998 (game01) | ✅ **OK** — adres lokaal op ens18 |
| `100.96.19.7` is bindbaar op game01 | bindtest op vrij poort 39999 (game01) | ✅ **OK** — adres lokaal op tailscale0 |
| `ip_nonlocal_bind=0` (niet-lokaal binden wordt geweigerd) | `/proc/sys/net/ipv4/ip_nonlocal_bind` = 0 | ✅ beide adressen zijn lokaal → geen probleem; een typefout in een bind-adres faalt **fail-fast** bij containerstart |
| Geen IPv6-listener meer na de bind-fix | Mechanisme: Docker poortmapping volgt exact het opgegeven bind-adres; een IPv4-bind-adres geeft `docker-proxy`/-iptables alleen voor dat IPv4-adres, `userland-proxy` aan ⇒ geen `[::]`-socket. Wordt ná uitvoering feitelijk bevestigd door V3 (`docker port`/`ss`) | ✅ ontwerp gegarandeerd, nog te valideren |
| Boot-volgorde docker t.o.v. tailscaled | `systemctl show docker -p After`: alleen `network-online.target`, **geen** tailscaled-afhankelijkheid | ⚠️ **Nieuw risico**: na een VM-boot waarbij Docker vóór Tailscale interfaces opstart, bestaat tailscale0 nog niet → bind op `100.96.19.7` faalt → minecraft-container start niet (fail-fast, géén exposure). Mitigatie in §4.5 |

---

## 4. Definitieve wijzigings- en rollbackinstructie (nog NIET uitgevoerd)

### 4.1 Exacte oude → nieuwe Compose-portbinding

**Bestand:** `/opt/pixelpeak/compose.yml` — dienst `minecraft` (huidige, rechtstreeks uitgelezen blok):

```yaml
    ports:
      - "25565:25565/tcp"
```

**Wordt:**

```yaml
    ports:
      - "10.20.27.143:25565:25565/tcp"
      - "100.96.19.7:25565:25565/tcp"
```

Enige verschil: één regel → twee regels. Alle overige dienstconfiguratie (image/digest, volumes, environment-keys, resource-limieten, restart) blijft byte-identiek.

### 4.2 Uitvoeringsstappen (via VM-admin op game01)

0. **Pre-check:** `ip -4 addr show ens18 | grep 10.20.27.143` en `ip -4 addr show tailscale0 | grep 100.96.19.7` — beide adressen moeten aanwezig zijn. Zo niet: niet uitvoeren.
1. **Pre-check moment:** server leeg (of whitelist-spelers verwittigd).
2. Back-up: `cp /opt/pixelpeak/compose.yml /opt/pixelpeak/compose.yml.before-sec02-bind` (alleen tijdens uitvoering; nu niet gemaakt).
3. Ports-blok conform §4.1 aanpassen.
4. Syntaxcheck (optioneel): `docker compose -f /opt/pixelpeak/compose.yml config --services` — toont alleen servicenames, geen secretwaarden (geen `.env`-interpolatie in deze output). Nooit kale `config` zonder `--services` draaien.
5. `docker compose up -d minecraft` — recreates alléén de minecraft-container (±30–60 s).
6. Validatie §5 onmiddellijk uitvoeren.

### 4.3 Behoud IPv4-firewallregels (uitdrukkelijk)

- De vier DOCKER-USER-regels voor 25565, de 8080-regels en de vangrail-DROP blijven **onveranderd** van kracht; er wordt géén enkele regel verwijderd, verzet of herschreven.
- `--ctorigdst 10.20.27.143`: blijft correct (LAN-doeleinde verandert niet). `-i tailscale0 → 100.96.19.7`: blijft correct en blijft de enige route voor tailnet-spelers. De vangrail-DROP houdt betekenis (verkeer naar bijv. `br-*`-adressen).
- De bind-fix verandert dus niets aan de IPv4-firewall; zij verplaatst alleen het luisterpunt.

### 4.4 Rollback (één stap, volledig omkeerbaar)

```
cp /opt/pixelpeak/compose.yml.before-sec02-bind /opt/pixelpeak/compose.yml
docker compose up -d minecraft
```

Terug naar de huidige toestand (`0.0.0.0`/`[::]`-binding). Volume `./minecraft/data` wordt niet aangeraakt → geen dataverlies. Firewallregels zijn nooit gewijzigd en hoeven dus ook niet teruggezet.

### 4.5 Bootrisico-mitigatie (nieuw, uit §3bis)

Indien na een VM-herstart de minecraft-container in fout staat omdat tailscale0 nog ontbrak: `systemctl restart tailscaled && docker start pixelpeak-minecraft` volstaat. Structurele optie (buiten SEC-02-scope, apart besluit): `docker.service` laten `After=tailscaled.service` ordenen via override, óf de Tailscale-bind door `(host-mode)`-aanpak vervangen. Dit wijzigt níét aan het SEC-02-ontwerp; het is een beschikbaarheids-, geen veiligheidsrisico (faalt gesloten).

---

## 5. Validatieplan (na uitvoering, mits toestemming)

| # | Test | Verwacht |
|---|---|---|
| V1 | LAN-client (binnen 10.20.0.0/16): `Test-NetConnection 10.20.27.143 -Port 25565` | True, spelverbinding mogelijk |
| V2 | Toegestane speler via tailnet → `100.96.19.7:25565` | True (huidige succesvolle route blijft) |
| V3 | op game01: `docker port pixelpeak-minecraft` en `ss -tlnp '( sport = :25565 )'` |Bindings exact `10.20.27.143:25565` + `100.96.19.7:25565`; **geen** `0.0.0.0`, **geen** `[::]` → bewijst taak 3 (geen IPv6-listener) |
| V4 | **Negatief IPv6:** identiteit **buiten** `group:pixelpeak-minecraft-players` → `Test-NetConnection fd7a:115c:a1e0::3337:1308 -Port 25565` | **False** (vóór de fix: True). Zie §5.1 hoe de juiste niet-toegestane identiteit wordt opgezet |
| V5 | **Negatief IPv4:** dezelfde niet-toegestane identiteit → `100.96.19.7 -Port 25565` | False (DOCKER-USER DROP; vastleggen of ACL de TCP al blokkeert dan wel DOCKER-USER — noteer wiens blokkeer) |
| V6 | Whitelistgedrag na recreatie: whitelist-speler kan joinen, niet-whitelisted account krijgt whitelist-bericht | ✅ |
| V7 | herstarttest (optioneel, agenderen): VM reboot → controleren of minecraft-container opstart (boot-risico §3bis) | Running; zo niet → §4.5 |

### 5.1 Negatieve test met een niet-toegestane identiteit (werkwijze)

1. **Huidige identiteit — ✔️ afgerond (2026-12-10, admin-console):** `JasonDeSmet2025@github` / `Jason_PC` is **lid** van `group:pixelpeak-minecraft-players` (groep → TCP 25565 → `tag:game`). De eerdere "True"-test was dus **geen** ACL-overtreding. Voor V4/V5 is alsnog een uitdrukkelijk **niet-toegestane** testidentiteit nodig (stap 2).
2. **Test-identiteit creëren:** tweede Tailscale-account (bijv. weg van de ACL-groep van de persoonlijke account, of een uitnodiging voor een test-account) op een tweede apparaat, OF een gast-/testnode die aan het tailnet wordt toegevoegd maar aan géén enkele MC-groep.
3. Controleren in de console dat deze identiteit **buiten** beide MC-regels valt (noch `pixelpeak-minecraft-players`, noch `minecraft-admins`).
4. Vanop dat apparaat: `Test-NetConnection fd7a:115c:a1e0::3337:1308 -Port 25565` (V4) en `100.96.19.7 -Port 25565` (V5). Beide **False** = afbakening klopt; noteer per test welk mechanisme blokkeert (ACL vs host-firewall) door `journalctl -u tailscaled`/`ip6tables -L` counts tijdens de test te lezen (optioneel).
5. Testapparaat na afloop uit het tailnet verwijderen (admin-beslissing).

---

## 6. Downtime, risico's, afhankelijkheden

- **Downtime:** 1× recreatie van de minecraft-container, ±30–60 s (world-reload). Agendapunt: moment met lege server; whitelist-spelers verwittigen.
- **Risico adres-fout:** `100.96.19.7` is een Tailscale-toewijzing; herregistratie van de node kan een IP-wijziging geven → bind faalt dan bij opstarten (duidelijke fout, geen sluip-expositie). Overweeg in Tailscale sticky IPs vast te zetten voor MC-nodes. Zie ook §3bis/§4.5 (boot-volgorde).
- **Afhankelijkheid:** geen enkele andere dienst deelt poort 25565; map-viewer en minedmap worden niet aangeraakt.
- **Open, buiten scope:** persistentie van DOCKER-USER-regels (SEC-02/R3 — apart item), Tailscale-ACL-export (SEC-07), SSH `[::]:22` (beleid).

---

*Uitgevoerde acties voor dit plan waren uitsluitend read-only (SSH-inspectie, audit-script, één uitgaande TCP-test vanaf deze werkplek). Er werd niets op de VM gewijzigd; er werd niets gecommit of gepusht; geen `.env`/geheimen gelezen.*

> **Statusupdate - 11 december 2026:** Dit document beschrijft de
> oorspronkelijke audit of migratieplanning. De Docker-netwerksegmentatie
> en specifieke Minecraft-poortbindings zijn inmiddels uitgevoerd.
> Zie het procesdossier en de actuele installatiehandleiding.
> De volledige functionele acceptatietesten staan afzonderlijk geregistreerd.
