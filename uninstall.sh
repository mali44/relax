#!/bin/bash

# =============================================================================
# RELAX Uninstaller
# =============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}[!]${NC} Uninstalling RELAX..."

# Check root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[-]${NC} Please run as root"
    exit 1
fi

# Stop and disable service
systemctl stop relax.service 2>/dev/null
systemctl disable relax.service 2>/dev/null

# Remove files
rm -f /etc/systemd/system/relax.service
rm -f /usr/local/bin/relax
rm -rf /etc/relax

# Reload systemd
systemctl daemon-reload

# Flush iptables (optional)
read -p "Flush all iptables rules? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    iptables -F
    iptables -X
    iptables -P INPUT ACCEPT
    iptables -P FORWARD ACCEPT
    iptables -P OUTPUT ACCEPT
    echo -e "${GREEN}[+]${NC} iptables flushed"
fi

echo -e "${GREEN}[+]${NC} RELAX uninstalled"
