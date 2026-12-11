#!/bin/bash
set -e

IPT="/usr/sbin/iptables"

# Bestaande verbindingen naar Jellyfin toestaan
$IPT -w -C DOCKER-USER -p tcp \
  -m conntrack --ctstate RELATED,ESTABLISHED \
  --ctorigdst 10.20.27.142 --ctorigdstport 8096 \
  -j ACCEPT 2>/dev/null || \
$IPT -w -I DOCKER-USER 1 -p tcp \
  -m conntrack --ctstate RELATED,ESTABLISHED \
  --ctorigdst 10.20.27.142 --ctorigdstport 8096 \
  -j ACCEPT

# Alleen edge01 toegang geven
$IPT -w -C DOCKER-USER -s 10.20.27.141/32 -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8096 \
  -j ACCEPT 2>/dev/null || \
$IPT -w -I DOCKER-USER 2 -s 10.20.27.141/32 -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8096 \
  -j ACCEPT

# Alle andere verbindingen naar Jellyfin blokkeren
$IPT -w -C DOCKER-USER -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8096 \
  -j DROP 2>/dev/null || \
$IPT -w -A DOCKER-USER -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8096 \
  -j DROP

# Adminapp: bestaande verbindingen toestaan
$IPT -w -C DOCKER-USER -p tcp \
  -m conntrack --ctstate RELATED,ESTABLISHED \
  --ctorigdst 10.20.27.142 --ctorigdstport 8081 \
  -j ACCEPT 2>/dev/null || \
$IPT -w -I DOCKER-USER 1 -p tcp \
  -m conntrack --ctstate RELATED,ESTABLISHED \
  --ctorigdst 10.20.27.142 --ctorigdstport 8081 \
  -j ACCEPT

# Adminapp: alleen edge01 toegang geven
$IPT -w -C DOCKER-USER -s 10.20.27.141/32 -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8081 \
  -j ACCEPT 2>/dev/null || \
$IPT -w -I DOCKER-USER 2 -s 10.20.27.141/32 -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8081 \
  -j ACCEPT

# Adminapp: alle andere verbindingen blokkeren
$IPT -w -C DOCKER-USER -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8081 \
  -j DROP 2>/dev/null || \
$IPT -w -A DOCKER-USER -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8081 \
  -j DROP

# Invite page: allow established connections
$IPT -w -C DOCKER-USER -p tcp \
  -m conntrack --ctstate RELATED,ESTABLISHED \
  --ctorigdst 10.20.27.142 --ctorigdstport 8082 \
  -j ACCEPT 2>/dev/null || \
$IPT -w -I DOCKER-USER 1 -p tcp \
  -m conntrack --ctstate RELATED,ESTABLISHED \
  --ctorigdst 10.20.27.142 --ctorigdstport 8082 \
  -j ACCEPT

# Invite page: only edge01
$IPT -w -C DOCKER-USER -s 10.20.27.141/32 -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8082 \
  -j ACCEPT 2>/dev/null || \
$IPT -w -I DOCKER-USER 2 -s 10.20.27.141/32 -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8082 \
  -j ACCEPT

# Invite page: block all other sources
$IPT -w -C DOCKER-USER -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8082 \
  -j DROP 2>/dev/null || \
$IPT -w -A DOCKER-USER -p tcp \
  -m conntrack --ctorigdst 10.20.27.142 --ctorigdstport 8082 \
  -j DROP
