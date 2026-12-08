#!/usr/bin/env bash
set -u

echo "Starting 5-second diagnostic capture (will auto-stop in 5s)..."
OUT="/tmp/vps-proton-diag.txt"
: >"$OUT"

# Run up -> wait 5s -> capture -> down
{
    /usr/local/bin/vps-proton up >>"$OUT" 2>&1 || true
    sleep 4
    {
        echo "=== IP4 RULE ==="
        ip -4 rule show
        echo "=== IP6 RULE ==="
        ip -6 rule show
        echo "=== MANGLE4 ==="
        iptables -t mangle -L -n -v
        echo "=== MANGLE6 ==="
        ip6tables -t mangle -L -n -v 2>/dev/null || true
        echo "=== NFT WG ==="
        nft list table ip wg-quick-wg-proton 2>/dev/null || true
        echo "=== WG SHOW ==="
        wg show wg-proton 2>/dev/null || true
        echo "=== DOCKER OUTBOUND TEST ==="
        docker exec reality-ezpz-engine-1 sh -c 'wget -qO- -T 3 https://api.ipify.org 2>&1 || curl -4 -s --max-time 3 https://api.ipify.org 2>&1' 2>&1 || true
    } >>"$OUT" 2>&1
    /usr/local/bin/vps-proton down >>"$OUT" 2>&1 || true
}

cat "$OUT"
rm -f "$OUT"
