
#!/usr/bin/env bash

# ============================================================
# BloodHound Active Directory Collection
#
# Kali:   192.168.0.10
# DC01:   10.20.0.10
# Domain: LAB.LOCAL
#
# Requires: bloodhound-python
# ============================================================

set -Eeuo pipefail
umask 077

DOMAIN="${1:-lab.local}"
DC_IP="${2:-10.20.0.10}"
DC_FQDN="${3:-DC01.lab.local}"

OUTDIR="$PWD/bloodhound-data"

mkdir -p "$OUTDIR"

echo "=========================================="
echo "     BLOODHOUND AD COLLECTION"
echo "=========================================="

# Check dependency
if ! command -v bloodhound-python >/dev/null 2>&1; then
    echo "[!] bloodhound-python is not installed."
    echo
    echo "Install it using your approved offline package:"
    echo "python3 -m pip install bloodhound"
    exit 1
fi

# Check DNS
echo "[*] Checking Domain Controller DNS..."

if ! getent hosts "$DC_FQDN" >/dev/null; then
    echo "[!] Cannot resolve $DC_FQDN"
    echo "[!] Check Kali DNS configuration."
    exit 1
fi

echo "[+] Domain Controller resolved."

# Request credentials
read -r -p "Domain username: " USERNAME

if [[ -z "$USERNAME" ]]; then
    echo "[!] Username cannot be empty."
    exit 1
fi

read -r -s -p "Domain password: " PASSWORD
echo

if [[ -z "$PASSWORD" ]]; then
    echo "[!] Password cannot be empty."
    exit 1
fi

# Timestamp results
STAMP=$(date +%Y%m%d_%H%M%S)

echo
echo "=========================================="
echo " COLLECTION CONFIGURATION"
echo "=========================================="

echo "Domain:     $DOMAIN"
echo "DC Address: $DC_IP"
echo "DC Host:    $DC_FQDN"
echo "Username:   $USERNAME"
echo "Output:     $OUTDIR"
echo

echo "[*] Starting BloodHound collection..."
echo "[*] Collection method: ALL"

# Execute collection
set +e

bloodhound-python \
    -d "$DOMAIN" \
    -u "$USERNAME" \
    -p "$PASSWORD" \
    -ns "$DC_IP" \
    -dc "$DC_FQDN" \
    -c All \
    --zip \
    --outputdirectory "$OUTDIR" \
    --outputprefix "bloodhound_${STAMP}"

STATUS=$?

set -e
unset PASSWORD

# Check results
echo

if [[ $STATUS -ne 0 ]]; then
    echo "[!] Collection failed."
    echo "[!] Check credentials, DNS, network connectivity,"
    echo "    time synchronization, and permissions."
    exit "$STATUS"
fi

echo "=========================================="
echo " COLLECTION COMPLETED"
echo "=========================================="

echo
echo "[+] Generated files:"

find "$OUTDIR" -maxdepth 1 \
    -type f -name "*${STAMP}*" -print

echo
echo "[+] Next step:"
echo "    Open BloodHound CE"
echo "    Administration -> Data Collection -> File Ingest"
echo "    Upload the generated ZIP archive."

echo
echo "[+] Collection finished."
