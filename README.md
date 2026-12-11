# PixelPeak Studios – Enterprise Networking

Enterprise Networking-integratieopdracht – Hoofdstuk 11.

## 1. Projectdoel

Dit project bouwt een gesegmenteerde labomgeving voor PixelPeak Studios. De omgeving combineert netwerksegmentatie, VPN-toegang, reverse proxy, centrale identiteit en applicatiespecifieke toegangscontrole.

## 2. Labomgeving

| VM | LAN-adres | Tailscale-adres | Rol |
|---|---|---|---|
| edge01 | 10.20.27.141 | 100.90.146.57 | Traefik en DNS |
| media01 | 10.20.27.142 | 100.101.10.36 | Authentik, Jellyfin, adminapp en uitnodigingspagina |
| game01 | 10.20.27.143 | 100.96.19.7 | Minecraft en wereldkaart |

Het gereserveerde adresblok is `10.20.27.0/24`. De VM-interfaces gebruiken het campusnetwerk `10.20.0.0/16` via vmbr0.

## 3. Architectuuroverzicht

- **edge01:** centraal toegangspunt voor webdiensten via Traefik en DNS.
- **media01:** hosting van Authentik, Jellyfin, de adminapp en de uitnodigingspagina.
- **game01:** hosting van de Minecraft-server en de wereldkaart.
- **Tailscale:** externe, beleidsgestuurde toegang tot de labomgeving.
- **Authentik:** centrale identiteit en groepsgebaseerde toegangscontrole.

Netwerktoegang en applicatieauthenticatie worden afzonderlijk gecontroleerd. Een geslaagde VPN-verbinding betekent dus niet automatisch dat een gebruiker toegang heeft tot een applicatie.

## 4. Repositorystructuur

- `docs/architecture/` – architectuur, resourcebudget en ontwerpbeslissingen.
- `docs/network/` – IP-plan, netwerkzones en netwerkbeveiliging.
- `docs/access/` – Tailscale, reverse proxy en identity-toegangsbeleid.
- `docs/operations/` – installatie, beheer en incidenten.
- `docs/testing/` – acceptatietests, testresultaten en bewijs.
- `proxmox/` – VM-inventaris en Proxmox-netwerkplan.
- `edge01/` – proxy- en DNS-configuratie.
- `media01/` – identity- en media-applicaties.
- `game01/` – Minecraft en wereldkaart.
- `scripts/` – ondersteunende scripts.

## 5. Documentatiestatus

De documentatie maakt onderscheid tussen:
- uitgevoerde en gecontroleerde configuratie;
- geplande wijzigingen;
- wijzigingen die nog op goedkeuring of uitvoering wachten.

Testresultaten worden alleen als PASS opgenomen wanneer ze daadwerkelijk zijn uitgevoerd en gecontroleerd.

## 6. Veiligheid en secrets

Secrets, wachtwoorden, tokens, private keys, lokale `.env`-bestanden, databases, Docker-volumes, Minecraft-werelden en mediabestanden horen niet in deze repository.

Gebruik `.env.example` uitsluitend als voorbeeld en bewaar echte configuratiewaarden lokaal.

## 7. Officiële opdracht

De repository volgt de vereisten uit de officiële [Enterprise Networking-integratieopdracht – Hoofdstuk 11](https://github.com/MathieuLeroy2/EnterpriseNetworking-Student/blob/main/Ch11/opdracht/student/ch11-enterprise-integratieopdracht-student.md).

## 8. Geimplementeerde beveiliging

- Afzonderlijke Docker-netwerken voor applicaties, identiteit en database.
- PostgreSQL gebruikt een intern Docker-netwerk zonder gepubliceerde hostpoort.
- SSH-beheer uitsluitend via Tailscale met publieke sleutels.
- Rootlogin en wachtwoordauthenticatie via SSH zijn uitgeschakeld.
- Permanente IPv4- en IPv6-firewallregels voor SSH.
- Minecraft gebruikt specifieke LAN- en Tailscale-poortbindings.
- MinedMap wordt uitsluitend handmatig gestart.
- Authentik verzorgt groepsautorisatie en TOTP voor de adminapp.

De functionele eindvalidatie wordt afzonderlijk bijgehouden in
docs/testing/acceptance-tests.md.
