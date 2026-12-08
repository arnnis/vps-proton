#!/usr/bin/env bash
set -u
echo "=== VERSION ==="
grep '^VERSION=' /usr/local/bin/vps-proton 2>/dev/null || echo "not installed"

echo "=== CTDIR TEST ==="
iptables -t mangle -N _T 2>/dev/null || iptables -t mangle -F _T
iptables -t mangle -A _T -i eth0 -m conntrack --ctdir ORIGINAL -j CONNMARK --set-mark 0xca6d
echo "CTDIR_RC=$?"
iptables -t mangle -F _T 2>/dev/null || true
iptables -t mangle -X _T 2>/dev/null || true

echo "=== ACTIVE SOCKETS (443/8443/22) ==="
ss -tnp | grep -E ':443 |:8443 |:22 ' || true

echo "=== IPv6 ADDR & NAT ==="
ip -6 -o addr show dev eth0 scope global 2>/dev/null || true
ip6tables -t nat -S 2>/dev/null || true
