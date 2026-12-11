#!/bin/bash
set -euo pipefail

for fw in iptables ip6tables; do

    if ! "$fw" -w -C INPUT ! -i tailscale0 -p tcp --dport 22 -j DROP 2>/dev/null; then
        "$fw" -w -I INPUT 1 ! -i tailscale0 -p tcp --dport 22 -j DROP
    fi

    if ! "$fw" -w -C INPUT -i lo -p tcp --dport 22 -j ACCEPT 2>/dev/null; then
        "$fw" -w -I INPUT 1 -i lo -p tcp --dport 22 -j ACCEPT
    fi
done
