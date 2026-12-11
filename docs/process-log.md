# PixelPeak Studios - Procesdossier

## 1. Chronologische opbouw

| Periode | Onderdeel | Werkzaamheden |
|---|---|---|
| November 2026 | Proxmox | Drie Debian VM's ingericht binnen het resourcebudget |
| November 2026 | Netwerk | Vaste IP-adressen en vmbr0 geconfigureerd |
| November 2026 | VPN | Tailscale, apparaattags en toegangsbeleid |
| November 2026 | DNS | Afzonderlijke campus- en Tailscale-DNS |
| November 2026 | Reverse proxy | Traefik en interne domeinnamen |
| November-december 2026 | Identiteit | Authentik, groepen, providers en enrollment |
| November-december 2026 | Applicaties | Jellyfin, Minecraft, MinedMap en adminapp |
| December 2026 | Beveiliging | Backendfirewalls en image-pinning |
| 10 december 2026 | Audit | Configuratie en beveiligingsbevindingen onderzocht |
| 11 december 2026 | Autorisatie | Ontbrekende Jellyfin-groepsbinding toegevoegd |
| 11 december 2026 | Documentatie | Configuraties verzameld en repository voorbereid |

## 2. Ontwerpbeslissingen

| Beslissing | Motivatie |
|---|---|
| Drie afzonderlijke VM's | Scheiding van proxy, identiteit en gaming |
| Tailscale | Beveiligde externe toegang |
| Split DNS | Verschillende IP-adressen voor campus en VPN |
| Traefik | Centraal toegangspunt voor webdiensten |
| Authentik | Centrale authenticatie en groepsautorisatie |
| TOTP voor Adminapp | Extra bescherming van beheertoegang |
| Minecraft-whitelist | Applicatiespecifieke toegangscontrole |
| MinedMap zonder netwerk | Beperken van onnodige netwerktoegang |
| Image-pinning | Beheersbare en reproduceerbare versies |
| Secrets buiten Git | Voorkomen van credential-lekken |

## 3. Problemen en troubleshooting

### Authentik en HTTPS

De OIDC-issuer moest overeenkomen met de externe HTTPS-URL.
De reverse-proxyconfiguratie en certificaatvertrouwensketen
werden onderzocht.

### Directe backendtoegang

Firewallregels werden gebruikt om directe toegang tot
Jellyfin en de wereldkaartbackend te beperken.

### Docker-netwerksegmentatie

De audit stelde vast dat media01 nog een gedeeld standaardnetwerk
gebruikt. Een afzonderlijk migratieplan werd opgesteld.

Status: uitgevoerd en technisch gecontroleerd op 11 december 2026.

### Minecraft-poortbinding

De audit stelde een wildcard-binding voor TCP 25565 vast.
Een migratieplan voor specifieke IPv4-bindings werd opgesteld.

Status: uitgevoerd en technisch gecontroleerd op 11 december 2026.

### DNS-controle

Op 11 december werd aanvankelijk minecraft.pixelpeak.test getest.
Na inspectie van dnsmasq bleek mc.pixelpeak.test de juiste naam.
De Tailscale-resolutie werd vervolgens succesvol gecontroleerd.

### Jellyfin-autorisatie

Op 11 december werd vastgesteld dat de Jellyfin-applicatie
geen groepsbinding had in Authentik.

De groep pp-media-users werd toegevoegd via de Jellyfin OIDC Group Mapping.
De mapping deelt de library PixelPeak Movies, zonder adminrechten. De
configuratie en playback zijn gecontroleerd; de negatieve Jellyfin-test is
eveneens vastgelegd. Het resterende Minecraft/VPN-deel van IAM-05 blijft
BLOCKED.

## 4. Controles per infrastructuurlaag

- Proxmox: VM-inventaris en resourcebudget.
- Netwerk: VirtIO-interfaces en vmbr0.
- VPN: actieve Tailscale-grants.
- DNS: configuratiebestanden en Tailscale-naamresolutie.
- Proxy: actieve Traefik-configuratiebestanden.
- Identiteit: groepen, providers, bindings en TOTP.
- Enrollment: uitnodiging, pending-account en redirect.
- Applicaties: verzamelde Compose-configuraties.

## 5. Technische referenties

- https://docs.docker.com/
- https://tailscale.com/kb/
- https://doc.traefik.io/traefik/
- https://docs.goauthentik.io/
- https://jellyfin.org/docs/
- https://pve.proxmox.com/pve-docs/
- https://github.com/itzg/docker-minecraft-server
- https://github.com/neocturne/minedmap

Deze referenties dienen voor installatie, configuratie
en verdere technische verificatie.

## 6. Reflectie

Bij een volgende implementatie zouden ik eerder beginnen met
negatieve toegangstesten, Docker-netwerksegmentatie en
het systematisch verzamelen van testbewijs.

Configuratiewijzigingen zouden vanaf het begin in Git worden
bijgehouden, met afzonderlijke commits per infrastructuurlaag.

Was op tijd begonnen maar dan lange tijd laten liggen. dus volgende keer vroeg aan beginnen 
maar blijven er aan werken.

## 7. Openstaande werkzaamheden

- Hostvrije Proxmox-opslag vaststellen voor PVE-01.
- De ontbrekende deeltesten voor SEC-01, SEC-02, VPN-03, VPN-04, IAM-05,
  IAM-06 en MC-02 uitvoeren of als BLOCKED behouden.
- Publieke evidence en documentatie vóór staging controleren op privacy en
  actuele links.
- Een volledige backup/restore en clean reinstall zijn niet gevalideerd.

Er worden geen niet-uitgevoerde testen als geslaagd vermeld.

## 8. Definitieve implementatieronde - 11 december 2026

| Onderdeel | Uitgevoerde wijziging | Controle |
|---|---|---|
| Docker | Drie afzonderlijke netwerken op media01 | Authentik bereikt database, Adminapp niet |
| Minecraft | Specifieke LAN- en Tailscale-bindings | TCP 25565 via Tailscale bereikbaar |
| RCON | Uitgeschakeld | TCP 25575 niet bereikbaar |
| MinedMap | Handmatige rendering via Compose-profiel | Renderer gestopt, mapviewer actief |
| SSH | Key-only, geen rootlogin of wachtwoordlogin | Nieuwe SSH-sessies succesvol op alle VM's |
| Firewall | SSH uitsluitend via Tailscale | IPv4- en IPv6-regels toegepast |
| Backendbeveiliging | Directe toegang beperkt | Negatieve verbindingstesten uitgevoerd |
| Onderhoud | 31 oude backup- en tijdelijke bestanden verwijderd | Alle Compose-configuraties geldig |
| Git | Nieuwe configuraties lokaal gesynchroniseerd | Bestanden gecontroleerd |

De bovenstaande controles zijn technische deelcontroles. De volledige actuele
status staat in docs/testing/acceptance-tests.md; de 28 officiële scenario's
worden daar afzonderlijk als PASS of BLOCKED vermeld.

Historische auditrapporten en migratieplannen zijn behouden
om de oorspronkelijke problemen en oplossingen te documenteren.
