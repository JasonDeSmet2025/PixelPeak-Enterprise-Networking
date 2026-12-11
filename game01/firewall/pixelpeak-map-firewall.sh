#!/bin/sh
set -e

# Verwijder oude Minecraft-regels met de verkeerde bestemmings-IP.
iptables -D DOCKER-USER -p tcp -m conntrack --ctstate ESTABLISHED,RELATED --ctorigdst 10.20.27.143 --ctorigdstport 25565 -j ACCEPT 2>/dev/null || true
iptables -D DOCKER-USER -i tailscale0 -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 25565 -j ACCEPT 2>/dev/null || true
iptables -D DOCKER-USER -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 25565 -j DROP 2>/dev/null || true

# MinedMap: alleen edge01 mag de mapviewer bereiken.
iptables -C DOCKER-USER -p tcp -m conntrack --ctstate ESTABLISHED,RELATED --ctorigdst 10.20.27.143 --ctorigdstport 8080 -j ACCEPT 2>/dev/null || \
iptables -I DOCKER-USER 1 -p tcp -m conntrack --ctstate ESTABLISHED,RELATED --ctorigdst 10.20.27.143 --ctorigdstport 8080 -j ACCEPT

iptables -C DOCKER-USER -s 10.20.27.141/32 -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 8080 -j ACCEPT 2>/dev/null || \
iptables -I DOCKER-USER 2 -s 10.20.27.141/32 -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 8080 -j ACCEPT

iptables -C DOCKER-USER -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 8080 -j DROP 2>/dev/null || \
iptables -I DOCKER-USER 3 -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 8080 -j DROP

# Minecraft: bestaande verbindingen toestaan.
iptables -C DOCKER-USER -p tcp -m conntrack --ctstate ESTABLISHED,RELATED --ctorigdstport 25565 -j ACCEPT 2>/dev/null || \
iptables -I DOCKER-USER 4 -p tcp -m conntrack --ctstate ESTABLISHED,RELATED --ctorigdstport 25565 -j ACCEPT

# Minecraft: LAN-toegang toestaan.
iptables -C DOCKER-USER -s 10.20.0.0/16 -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 25565 -j ACCEPT 2>/dev/null || \
iptables -I DOCKER-USER 5 -s 10.20.0.0/16 -p tcp -m conntrack --ctorigdst 10.20.27.143 --ctorigdstport 25565 -j ACCEPT

# Minecraft: Tailscale-verkeer doorlaten naar de Tailscale-ACL.
iptables -C DOCKER-USER -i tailscale0 -p tcp -m conntrack --ctorigdst 100.96.19.7 --ctorigdstport 25565 -j ACCEPT 2>/dev/null || \
iptables -I DOCKER-USER 6 -i tailscale0 -p tcp -m conntrack --ctorigdst 100.96.19.7 --ctorigdstport 25565 -j ACCEPT

# Minecraft: alle overige toegang blokkeren.
iptables -C DOCKER-USER -p tcp -m conntrack --ctorigdstport 25565 -j DROP 2>/dev/null || \
iptables -I DOCKER-USER 7 -p tcp -m conntrack --ctorigdstport 25565 -j DROP
