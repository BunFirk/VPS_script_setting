#!/bin/bash

echo "Starting!"
echo "Updating system..."

sudo apt update && sudo apt upgrade -y

echo "---------- SUCCES UPDATE ----------"
echo " "
echo "Installing UFW..."

sudo apt install ufw -y

echo "Setting UFW..."

ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 2096/tcp
ufw allow 8443/tcp
ufw enable

echo "Install 3x-ui..."

bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)

echo "---------- SUCCES INSTALL 3x-ui ----------"
echo " "
echo "Issuing TLS certificate via acme.sh..."

SERVER_IP=$(curl -s https://api.ipify.org)
DOMAIN="$(echo "$SERVER_IP" | tr '.' '-').sslip.io"

echo "Detected server IP: $SERVER_IP"
echo "Using domain: $DOMAIN"

curl https://get.acme.sh | sh -s email=admin@$DOMAIN

CERT_DIR="/root/cert"
mkdir -p "$CERT_DIR"

~/.acme.sh/acme.sh --set-default-ca --server letsencrypt

ufw allow 80/tcp

~/.acme.sh/acme.sh --issue -d "$DOMAIN" --standalone --httpport 80

~/.acme.sh/acme.sh --install-cert -d "$DOMAIN" \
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