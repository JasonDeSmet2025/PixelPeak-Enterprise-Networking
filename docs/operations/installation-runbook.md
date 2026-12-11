# PixelPeak Studios - Installation Runbook

## 1. Proxmox

Maak drie Debian 13 VM's aan op vmbr0.

| VM | VMID | vCPU | RAM | Disk |
|---|---|---|---|---|
| edge01 | 101 | 1 | 1024 MiB | 10 GiB |
| media01 | 102 | 2 | 3072 MiB | 28 GiB |
| game01 | 103 | 2 | 3584 MiB | 12 GiB |
| **Totaal** |  | **5** | **7680 MiB (7,5 GiB)** | **50 GiB** |

Gebruik VirtIO-netwerkinterfaces en schakel de firewall-vlag in.

## 2. Basisconfiguratie

- Configureer de vaste IP-adressen volgens het IP-plan.
- Installeer beveiligingsupdates.
- Configureer SSH met publieke sleutels.
- Bewaar private SSH-sleutels uitsluitend op de beheerclient.
- Installeer Docker Engine en Docker Compose.
- Installeer Tailscale op de drie VM's.
- Ken de functionele apparaattags toe.
- Configureer het Tailscale-toegangsbeleid.

## 3. edge01

LAN: 10.20.27.141
Tailscale: 100.90.146.57

Installatiemap: /opt/pixelpeak/traefik

- Plaats de Traefik Compose-configuratie.
- Plaats traefik.yml en de dynamische configuratiebestanden.
- Configureer lokale TLS-certificaten.
- Bewaar private certificaatsleutels buiten Git.
- Installeer dnsmasq.
- Configureer de afzonderlijke LAN- en Tailscale-DNS-services.
- Configureer split DNS voor pixelpeak.test.

Controlecommando's:

    docker compose config --quiet
    docker compose ps
    systemctl status dnsmasq
    systemctl status dnsmasq-tailscale
    ss -lntu

## 4. media01

LAN: 10.20.27.142
Tailscale: 100.101.10.36

Installatiemap: /opt/pixelpeak

Diensten:

- PostgreSQL
- Authentik server en worker
- Jellyfin
- Adminapp
- Enrollmentpagina

Plaats media01/compose.yml en media01/compose.override.yml samen in /opt/pixelpeak. Het override-bestand configureert de afzonderlijke applicatie-, identity- en databasenetwerken.

Vervang alle gesaniteerde secretwaarden door lokaal
gegenereerde secrets voordat de diensten worden gestart.

Bouw de Adminapp en enrollmentpagina met hun Dockerfiles.
Gebruik de imagenamen uit het Compose-bestand.

Configureer Authentik volgens de Identity Access Matrix
en Enrollment Lifecycle.

Configureer Jellyfin met de SSO-plugin en OIDC-provider.
Configureer Forward Auth voor Adminapp en wereldkaart.
Beperk directe backendtoegang met firewallregels.

Controlecommando's:

    docker compose config --quiet
    docker compose ps
    docker network ls
    iptables -S DOCKER-USER

## 5. game01

LAN: 10.20.27.143
Tailscale: 100.96.19.7

Installatiemap: /opt/pixelpeak

- Plaats game01/compose.yml.
- Configureer Minecraft met online mode en whitelist.
- Houd RCON uitgeschakeld.
- Configureer MinedMap met read-only toegang tot werelddata.
- Configureer de mapviewer.
- Beperk de mapviewer tot edge01.
- Beperk Minecraft-toegang volgens het netwerkbeleid.

Controlecommando's:

    docker compose config --quiet
    docker compose ps
    docker port pixelpeak-minecraft
    ss -lntu
    iptables -S DOCKER-USER

## 6. Diensten starten

Voer vanuit de betreffende installatiemap als bevoegde
beheerder de volgende commando's uit:

    docker compose config --quiet
    docker compose up -d
    docker compose ps

## 7. Validatie

- Controleer het Proxmox-resourcebudget.
- Controleer DNS via campus en Tailscale.
- Controleer Traefik-routing.
- Controleer TLS-certificaten.
- Controleer positieve en negatieve toegangsrechten.
- Controleer TOTP voor de Adminapp.
- Controleer enrollment en offboarding.
- Controleer Minecraft en de wereldkaart.

Zie docs/testing/acceptance-tests.md.

## 8. Bekende beperkingen

- Niet alle HTTPS-routes en certificaatvertrouwensketens zijn gevalideerd.
- Acht deeltesten blijven BLOCKED; zie de actuele testmatrix.
- Een volledige backup- en herstelprocedure is nog niet gevalideerd.
- Campusgebonden tests vereisen toegang tot het campusnetwerk.
## 9. Reproduceerbaarheid

Deze handleiding beschrijft de bestaande infrastructuur
en de belangrijkste installatie- en configuratiestappen.

Een volledige herinstallatie vanuit de repository is nog
niet getest. Secrets, certificaten en runtimegegevens
worden bewust niet gepubliceerd.

## 10. SSH-hardening op alle drie de VM's

Gebruik de bestanden uit scripts/ssh-hardening.

Controleer eerst Tailscale-toegang en publieke-sleutelauthenticatie.
Behoud toegang tot de Proxmox-console voor herstel.

Installeer als root vanuit de map met de beveiligingsbestanden:

    install -m 644 00-pixelpeak-hardening.conf /etc/ssh/sshd_config.d/
    install -m 755 pixelpeak-ssh-firewall.sh /usr/local/sbin/
    install -m 644 pixelpeak-ssh-firewall.service /etc/systemd/system/
    sshd -t
    systemctl daemon-reload
    systemctl enable --now pixelpeak-ssh-firewall.service
    systemctl reload ssh

Controleer daarna met een nieuwe SSH-verbinding via Tailscale.

## 11. Docker-netwerksegmentatie op media01

- pixelpeak-app: Jellyfin, Adminapp en Invite.
- pixelpeak-identity: Authentik server en worker.
- pixelpeak-db: PostgreSQL en beide Authentik-componenten.
- Het databasenetwerk is intern.
- PostgreSQL heeft geen gepubliceerde hostpoort.

## 12. Minecraft en handmatige wereldkaart

Minecraft publiceert TCP 25565 uitsluitend op:

- 10.20.27.143
- 100.96.19.7

Start de normale diensten met docker compose up -d.

Genereer de wereldkaart uitsluitend wanneer nodig:

    cd /opt/pixelpeak
    docker compose run --rm --no-deps minedmap

De renderer gebruikt het profiel render, heeft geen watch-modus
en wordt niet automatisch herstart.
