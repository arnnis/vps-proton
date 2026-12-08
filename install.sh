#!/usr/bin/env bash
set -euo pipefail

# One-command installer for vps-proton
REPO="${VPS_PROTON_REPO:-Alireza/vps-proton}"
BRANCH="${VPS_PROTON_BRANCH:-main}"
RAW_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}/vps-proton"
TMP_BIN="$(mktemp)"

cleanup() {
    rm -f "$TMP_BIN"
}
trap cleanup EXIT

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "Error: Please run as root (e.g., curl -fsSL ... | sudo bash)" >&2
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    apt-get update -qq && apt-get install -y -qq curl ca-certificates
fi

echo "Downloading vps-proton from ${RAW_URL}..."
curl -fsSL "$RAW_URL" -o "$TMP_BIN"
chmod +x "$TMP_BIN"

exec "$TMP_BIN" install
