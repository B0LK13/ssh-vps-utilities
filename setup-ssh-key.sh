#!/bin/bash

# SSH Key Setup Script for VPS - Termius Compatible
# Run this script manually on each VPS server
# Compatible with: Termius, OpenSSH, PuTTY (with conversion)

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# The public key to add (Ed25519 - compatible with Termius)
SSH_PUBLIC_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIgPnGscNOEnk2cxuHnH+I2fe02ReP6VdlZDuI21ndJ6 wjbol@probook-bolkdev"

echo -e "${GREEN}=== SSH Key Setup Script (Termius Compatible) ===${NC}"
echo ""

# Create .ssh directory if it doesn't exist
if [ ! -d "$HOME/.ssh" ]; then
    echo -e "${YELLOW}Creating .ssh directory...${NC}"
    mkdir -p "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"
    echo -e "${GREEN}✓ Created .ssh directory${NC}"
else
    echo -e "${GREEN}✓ .ssh directory already exists${NC}"
fi

# Backup existing authorized_keys if it exists
if [ -f "$HOME/.ssh/authorized_keys" ]; then
    BACKUP_FILE="$HOME/.ssh/authorized_keys.backup.$(date +%Y%m%d_%H%M%S)"
    echo -e "${YELLOW}Backing up existing authorized_keys to $BACKUP_FILE...${NC}"
    cp "$HOME/.ssh/authorized_keys" "$BACKUP_FILE"
    echo -e "${GREEN}✓ Backup created${NC}"
fi

# Add the public key to authorized_keys
echo -e "${YELLOW}Adding SSH public key...${NC}"
if ! grep -q "$SSH_PUBLIC_KEY" "$HOME/.ssh/authorized_keys" 2>/dev/null; then
    echo "$SSH_PUBLIC_KEY" >> "$HOME/.ssh/authorized_keys"
    chmod 600 "$HOME/.ssh/authorized_keys"
    echo -e "${GREEN}✓ SSH key added successfully${NC}"
else
    echo -e "${YELLOW}⚠ SSH key already exists in authorized_keys${NC}"
fi

# Set correct permissions
echo -e "${YELLOW}Setting correct permissions...${NC}"
chmod 700 "$HOME/.ssh"
chmod 600 "$HOME/.ssh/authorized_keys"
chown -R $(whoami):$(whoami) "$HOME/.ssh" 2>/dev/null || true
echo -e "${GREEN}✓ Permissions set correctly${NC}"

echo ""
echo -e "${GREEN}=== SSH Key Setup Complete ===${NC}"
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Your key is compatible with Termius!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}To set up in Termius:${NC}"
echo -e "  1. Copy your private key from: ${GREEN}~/.ssh/id_ed25519${NC}"
echo -e "  2. In Termius: Host → Import Key → Paste the key"
echo -e "  3. Connect to: ${GREEN}$(whoami)@$(hostname -I | awk '{print $1}')${NC}"
echo ""
echo -e "${YELLOW}To secure your server, run:${NC}"
echo -e "  ${GREEN}sudo ./harden-ssh.sh${NC}"
echo ""
