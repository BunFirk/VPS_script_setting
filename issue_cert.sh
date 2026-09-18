#!/bin/bash
set -e

echo "Starting TLS certificate setup (acme.sh)..."

SERVER_IP=$(curl -s https://api.ipify.org)
DOMAIN="$(echo "$SERVER_IP" | tr '.' '-').sslip.io"
CERT_DIR="/root/cert"

echo "Detected server IP: $SERVER_IP"
echo "Using domain: $DOMAIN"

mkdir -p "$CERT_DIR"

apt update && apt install -y cron socat >/dev/null 2>&1 || true
systemctl enable --now cron >/dev/null 2>&1 || true

if [ ! -f "$HOME/.acme.sh/acme.sh" ]; then
    echo "Installing acme.sh..."
    TMP_DIR=$(mktemp -d)
    curl -Ls https://github.com/acmesh-official/acme.sh/archive/master.tar.gz -o "$TMP_DIR/acme.tar.gz"
    tar -xzf "$TMP_DIR/acme.tar.gz" -C "$TMP_DIR"
    (cd "$TMP_DIR/acme.sh-master" && ./acme.sh --install --force --accountemail "admin@$DOMAIN")
    rm -rf "$TMP_DIR"
else
    echo "acme.sh already installed, skipping install."
fi

ACME="$HOME/.acme.sh/acme.sh"

"$ACME" --set-default-ca --server letsencrypt

ufw allow 80/tcp >/dev/null 2>&1 || true

if "$ACME" --list | grep -q "$DOMAIN"; then
    echo "Certificate for $DOMAIN already issued, renewing (force)..."
    "$ACME" --renew -d "$DOMAIN" --standalone --httpport 80 --force
else
    echo "Issuing new certificate for $DOMAIN..."
    "$ACME" --issue -d "$DOMAIN" --standalone --httpport 80
fi

"$ACME" --install-cert -d "$DOMAIN" \
  --key-file "$CERT_DIR/private.key" \
  --fullchain-file "$CERT_DIR/fullchain.pem" \
  --reloadcmd "systemctl restart x-ui"

echo "---------- SUCCES CERT ISSUE ----------"
echo " "
echo "Certificate installed to $CERT_DIR"
echo "In the 3x-ui panel, set the inbound TLS certificate to:"
echo "  Public Key:  $CERT_DIR/fullchain.pem"
echo "  Private Key: $CERT_DIR/private.key"
echo "And set SNI / domain to: $DOMAIN"
