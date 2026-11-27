#!/usr/bin/env bash
set -Eeuo pipefail

TARGET="${1:-10.20.0.0/24}"
OUTDIR="${OUTDIR:-./results}"
mkdir -p "$OUTDIR"

command -v nmap >/dev/null || { echo "ERROR: nmap is not installed."; exit 1; }

STAMP="$(date +%Y%m%d_%H%M%S)"
OUT="$OUTDIR/hosts_${STAMP}"
echo "[*] Discovering hosts in $TARGET"
echo "[*] Results: ${OUT}.nmap"
sudo nmap -sn -n "$TARGET" -oA "$OUT"
echo
echo "[+] Host discovery complete."
echo "    Review: ${OUT}.nmap"
