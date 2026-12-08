# vps-proton

Route **all outbound traffic** on your Ubuntu VPS through **Proton VPN WireGuard** while **excluding SSH** (and inbound WAN reply traffic) so you never get locked out of your server.

Designed for maximum throughput and minimal overhead—and works seamlessly with **VLESS / Xray / V2Ray** servers (clients connect to your VPS as usual, while all outbound proxied traffic exits through Proton VPN).

## Features

- **One-command install & clean uninstall** (`systemd` service included, auto-starts on boot)
- **SSH always reachable** — auto-detects `sshd` port(s) and uses kernel policy-based routing (`ip rule` + `CONNMARK`) so SSH never drops
- **VLESS / V2Ray friendly** — inbound connections to your VPS public IP reply via the WAN interface, while all outbound VPS & proxy traffic routes through Proton VPN
- **Easy config switching** — store multiple Proton `.conf` files in `~/vps-proton-configs/` and switch by name or interactive menu
- **Zero performance penalty**:
  - Pure kernel-space WireGuard (`wireguard` module)
  - Auto-calculated optimal `MTU` (`WAN_MTU - 80`, max `1420`) + `TCPMSS --clamp-mss-to-pmtu`
  - Enables `fq` + `TCP BBR` congestion control (when supported by kernel)
  - Loose `rp_filter=2` for clean asymmetric policy routing
- **Reliable DNS handling** — works with `systemd-resolved`, `resolvconf`, or `/etc/resolv.conf` without `resolvconf: command not found` errors

---

## One-Command Install & Menu

Run on your Ubuntu VPS (Ubuntu 20.04 / 22.04 / 24.04+):

```bash
curl -fsSL https://raw.githubusercontent.com/arnnis/vps-proton/main/vps-proton | sudo bash
```

- **First run:** installs dependencies, kernel tuning, `systemd` service, and creates `~/vps-proton-configs/`.
- **Already installed:** opens the interactive menu (**Switch config**, **Status & IP**, **Start/Stop**, **Reinstall/Update**, **Uninstall**). You can also open the menu anytime with `sudo vps-proton`.

---

## Quick Start

1. **Put your Proton VPN WireGuard `.conf` files in `~/vps-proton-configs/`**

   Download one or more WireGuard `.conf` files from your Proton VPN dashboard and copy them into `~/vps-proton-configs/` (no `sudo` needed).

2. **Open the menu and select a config**

   Run the same one-liner (or `sudo vps-proton`) and choose **1) Switch / Select VPN config**, or switch directly by name:

   ```bash
   sudo vps-proton switch switzerland
   ```

3. **Verify status & outbound IP**

   ```bash
   sudo vps-proton status
   ```

   You should see your Proton VPN exit IP as the outbound IPv4, while your SSH session stays connected.

---

## Commands

| Command | Description |
|---|---|
| `sudo vps-proton` | Open interactive menu (switch, status, start/stop, reinstall, uninstall) |
| `sudo vps-proton switch [name]` | Switch to a config (interactive menu if `name` is omitted) |
| `sudo vps-proton list` | List all saved configs and highlight the active one |
| `sudo vps-proton start` / `stop` / `restart` | Control the VPN service |
| `sudo vps-proton status` | Show active config, WireGuard stats, SSH bypass info, and public IP |
| `sudo vps-proton reinstall` | Reinstall / update to the latest version |
| `sudo vps-proton uninstall [--purge]` | Stop VPN, restore original routing, and remove service/binary |

---

## Configuration

Optional overrides can be set in `/etc/vps-proton/config.env`:

```bash
# Config folder path (defaults to ~/vps-proton-configs)
CONFIGS_DIR="/home/ubuntu/vps-proton-configs"

# Override auto-detected SSH ports (space or comma-separated)
SSH_PORTS="22"
```

---

## How It Works

1. **Outbound VPS traffic** (including VLESS/Xray outbound connections, `curl`, `apt`, etc.) has no bypass mark and routes through `wg-proton` (Proton VPN).
2. **Inbound connections to your VPS public IP** (SSH, VLESS inbound, etc.) are connection-marked (`CONNMARK 0x100`) on `PREROUTING` for `NEW` packets arriving on the WAN interface, and their replies are routed back out the original WAN gateway via routing table `100` (priority `100`).
3. **SSH safety net**: Detected `sshd` source ports are also explicitly marked in `OUTPUT` so even pre-existing SSH sessions remain uninterrupted when toggling or switching configs.
