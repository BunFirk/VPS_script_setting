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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$SCRIPT_DIR/issue_cert.sh"