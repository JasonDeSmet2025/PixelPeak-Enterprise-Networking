# Bewijsindex

Uitvoerder: Jason De Smet. Testdatum: 11 december 2026.

De actuele status staat in [acceptance-tests.md](../acceptance-tests.md). Deze
index verwijst naar het beschikbare bewijs per officiële test-ID. `BLOCKED`
betekent dat het scenario slechts gedeeltelijk is bewezen.

## Status en bewijs

| ID | Status | Bewijs |
|---|---|---|
| PVE-01 | BLOCKED | [resources](proxmox-netwerkbeveiliging/PVE-01-01-resources.png) |
| SEC-01 | BLOCKED | [guest](proxmox-netwerkbeveiliging/SEC-01-01-external-guest-denied.png), [segmentatie](proxmox-netwerkbeveiliging/SEC-01-02-netbird-segmentation.png) |
| SEC-02 | BLOCKED | [admin-denied](proxmox-netwerkbeveiliging/SEC-02-01-playtester-admin-denied.png) |
| MGT-01 | PASS | [SSH](MGT-01-01-ssh-connectivity.txt), [admin access](proxmox-netwerkbeveiliging/MGT-01-02-ssh-admin-access.png) |
| VPN-01 | PASS | [Jellyfin SSO](tailscale-dns/VPN-01-01-jellyfin-sso-access.png) |
| VPN-02 | PASS | [Minecraft connectivity](tailscale-dns/VPN-02-01-minecraft-connectivity.png) |
| VPN-03 | BLOCKED | Geen afzonderlijke media-only identiteit beschikbaar |
| VPN-04 | BLOCKED | [scope](VPN-04-01-ssh-scope.txt), [zonder sleutel](tailscale-dns/VPN-04-02-ssh-without-key-denied.png) |
| DNS-01 | PASS | [resolution](DNS-01-01-resolution.txt), [Tailscale](tailscale-dns/DNS-01-02-tailscale-resolution.png), [LAN](tailscale-dns/DNS-01-03-lan-resolution.png) |
| PRX-01 | PASS | [routes](PRX-01-01-routes.txt), [HTTPS](reverse-proxy-backendisolatie/PRX-01-02-https-routes.png), [LAN](reverse-proxy-backendisolatie/PRX-01-03-lan-https-routes.png) |
| PRX-02 | PASS | [direct denied](PRX-02-01-direct-jellyfin-denied.txt), [backends](reverse-proxy-backendisolatie/PRX-02-03-tailscale-backends-denied.png) |
| PRX-03 | PASS | [backends denied](PRX-03-01-backends-denied.txt) |
| WEB-01 | PASS | [LAN invite](WEB-01-01-invite.png), [Tailscale invite](reverse-proxy-backendisolatie/WEB-01-02-tailscale-public-invite.png) |
| WEB-02 | PASS | [source segmentation](WEB-02-01-source-segmentation.txt) |
| JEL-01 | PASS | [playback](jellyfin/JEL-01-04-test-media-playback.png), [Group Mapping](jellyfin/JEL-01-05-group-mapping.png) |
| JEL-02 | PASS | [denied](jellyfin/JEL-02-01-playtester-denied.webp.png) |
| IAM-01 | PASS | [TOTP](authentik/IAM-01-02-totp-required.png), [authorized](authentik/IAM-01-03-admin-mfa-authorized.webp.png), [admin](IAM-01-01-admin-authorized.png) |
| IAM-02 | PASS | [tekst](IAM-02-01-header-spoof-denied.txt), [screenshot](authentik/IAM-02-02-header-spoof-denied.png) |
| IAM-03 | PASS | [registration](authentik/IAM-03-01-registration-success.png), [account](authentik/IAM-03-02-pending-account.webp.png), [group](authentik/IAM-03-03-pending-group.webp.png) |
| IAM-04 | PASS | [reused](authentik/IAM-04-01-reused-invitation-denied.webp.png), [invalid](authentik/IAM-04-02-invalid-invitation-denied.webp.png), [expired](authentik/IAM-04-03-expired-invitation-denied.webp.png) |
| IAM-05 | BLOCKED | [Jellyfin](authentik/IAM-05-01-pending-jellyfin-denied.webp.png), [admin](authentik/IAM-05-02-pending-admin-denied.webp.png), [map](authentik/IAM-05-03-pending-map-denied.webp.png) |
| IAM-06 | BLOCKED | Geen volledig approval/offboardingbewijs |
| MAP-01 | PASS | [authorized](minecraft/MAP-01-authorized-access.png) |
| MAP-02 | PASS | [admin](MAP-02-01-admin-denied.png), [unauthorized](minecraft/MAP-02-unauthorized-denied.png) |
| MAP-03 | PASS | [tekst](MAP-03-01-backend-spoof-denied.txt), [screenshot](minecraft/MAP-03-header-spoofing.png) |
| FAIL-01 | PASS | [SSO failure](fail-case/FAIL-01-jellyfin-sso-unavailable.png), [availability](fail-case/FAIL-01-service-availability.png), [recovery](fail-case/FAIL-01-service-recovery.png), [SSO recovery](fail-case/FAIL-01-sso-recovery.png) |
| MC-01 | PASS | [join](minecraft/MC-01-01-authorized-player-joined.webp.png), [log](minecraft/MC-01-02-server-join-log.webp.png), [persistentie](minecraft/MC-01-world-persistence.png) |
| MC-02 | BLOCKED | [RCON](MC-02-01-rcon-denied.txt), [RCON screenshot](minecraft/MC-02-rcon-denied.png), [whitelist](minecraft/MC-02-whitelist-denied.png), [security](minecraft/MC-02-whitelist-security.png) |

## Historisch bewijs

De volgende bestanden zijn behouden als tussenstand van de Jellyfin-fout en
worden niet als actuele PASS gebruikt:

- [JEL-01-00-test-media-empty.png](JEL-01-00-test-media-empty.png)
- [JEL-01-01-policy-save-unauthorized.txt](JEL-01-01-policy-save-unauthorized.txt)
- [JEL-01-02-policy-persistent.png](JEL-01-02-policy-persistent.png)
- [JEL-01-03-test-media-library-zero-items.png](JEL-01-03-test-media-library-zero-items.png)

## Privacycontrole

Bewijs mag geen wachtwoorden, tokens, cookies, uitnodigingslinks, TOTP-codes,
QR-codes of private keys bevatten. Het publieke CA-certificaat
[pixelpeak-ca.crt](../../../pixelpeak-ca.crt) bevat geen private key en wordt
bewust als publiek trust-anchor-certificaat gepubliceerd; de private sleutel
blijft buiten Git. Controleer browser-URL’s opnieuw vóór staging.

De playback-screenshot toont testmedia; gebruik uitsluitend legale testmedia.
De actuele Jellyfin-configuratie staat beschreven in
[acceptance-tests.md](../acceptance-tests.md#jellyfin-group-mapping).
