#!/bin/bash

# =============================================================================
# RELAX Installer
# =============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo '  ____  _____ _        _    __  __'
echo ' |  _ \| ____| |      / \   \ \/ /'
echo ' | |_) |  _| | |     / _ \   \  / '
echo ' |  _ <| |___| |___ / ___ \  /  \ '
echo ' |_| \_\_____|_____/_/   \_\/_/\_\'
echo -e "${NC}"
echo -e " ${YELLOW}RELAX Eases Lockdown And Xgress${NC}"
echo ""
echo -e "${GREEN}[+]${NC} Installing RELAX..."

# Check root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[-]${NC} Please run as root"
    exit 1
fi

# Create directory structure
mkdir -p /etc/relax/presets

# Copy config files
cp config.yml /etc/relax/
cp base.conf /etc/relax/
cp active.conf /etc/relax/
cp presets/* /etc/relax/presets/

# Copy main script
cp relax /usr/local/bin/
chmod +x /usr/local/bin/relax

# Create systemd service
cat > /etc/systemd/system/relax.service << 'EOF'
[Unit]
Description=RELAX Firewall
After=network.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/relax reload
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable relax.service

# Install iptables-persistent if not present
if ! dpkg -l | grep -q iptables-persistent; then
    echo -e "${GREEN}[+]${NC} Installing iptables-persistent..."
    DEBIAN_FRONTEND=noninteractive apt-get install -y iptables-persistent
fi

# Apply firewall
echo -e "${GREEN}[+]${NC} Applying firewall rules..."
/usr/local/bin/relax reload

echo ""
echo -e "${GREEN}[+]${NC} Installation complete!"
echo ""
echo -e "Configuration: ${YELLOW}/etc/relax/config.yml${NC}"
echo -e "Base ports:    ${YELLOW}/etc/relax/base.conf${NC}"
echo -e "Presets:       ${YELLOW}/etc/relax/presets/${NC}"
echo ""
echo "Usage:"
echo "  relax status     - Show current state"
echo "  relax presets    - List available presets"
echo "  relax load smb   - Load SMB preset"
echo "  relax add 4444   - Add custom port"
echo "  relax reset      - Clear active ports"
echo "  relax config     - Edit configuration"
echo ""
