#!/usr/bin/env bash
# Usage: ./02_service_and_enum.sh 10.20.0.10
set -Eeuo pipefail

TARGET="${1:?Usage: $0 <target-IP>}"
OUTDIR="${OUTDIR:-./results}"
mkdir -p "$OUTDIR"
command -v nmap >/dev/null || { echo "ERROR: nmap is not installed."; exit 1; }

STAMP="$(date +%Y%m%d_%H%M%S)"
BASE="$OUTDIR/${TARGET}_${STAMP}"


# searching tcp ports for common AD services

echo "[*] TCP service/version scan: $TARGET"
sudo nmap -n -Pn -sV --version-light --reason \
  -p 53,88,135,139,389,445,464,593,636,3268,3269,3389,5985,5986 \
  "$TARGET" -oA "${BASE}_ad_tcp"

# udp scan for common AD services

echo
echo "[*] UDP scan of common AD infrastructure ports: $TARGET"
echo "[*] This can take a while; only common DNS/Kerberos/SNMP ports are checked."
sudo nmap -n -Pn -sU --version-light \
  -p 53,88,123,137,161,389,464 \
  # 88 for kerberos, 123 for NTP, 137 for NetBIOS, 161 for SNMP, 389 for LDAP, 464 for Kerberos password change
  "$TARGET" -oA "${BASE}_ad_udp"

echo
echo "[+] Enumeration complete. Review the .nmap files in $OUTDIR."
echo "[!] This script identifies services; it does not exploit them or attempt passwords."
