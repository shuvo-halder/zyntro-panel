#!/bin/bash
# Zyntro Panel - ISPConfig Dashboard Redesign Installer
# Usage: curl -sSL https://raw.githubusercontent.com/shuvo-halder/zyntro-panel/main/install-zyntro.sh | bash

set -e

REPO="https://github.com/shuvo-halder/zyntro-panel.git"
BRANCH="main"
TMPDIR="/tmp/zyntro-panel-$$"
ISPCONFIG_DIR="/usr/local/ispconfig/interface/web"
BACKUP_DIR="/usr/local/ispconfig/interface/web-backup-$(date +%Y%m%d%H%M%S)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "============================================"
echo "  Zyntro Panel Installer"
echo "  ISPConfig Dashboard Redesign"
echo "============================================"
echo ""

# Check root
if [ "$(id -u)" -ne 0 ]; then
    echo -e "${RED}Error: This script must be run as root.${NC}"
    exit 1
fi

# Check ISPConfig installed
if [ ! -d "$ISPCONFIG_DIR" ]; then
    echo -e "${RED}Error: ISPConfig not found at $ISPCONFIG_DIR${NC}"
    echo "Install ISPConfig first: wget -O - https://get.ispconfig.org | sh"
    exit 1
fi

# Check git
if ! command -v git &> /dev/null; then
    echo -e "${YELLOW}Installing git...${NC}"
    apt-get update -qq && apt-get install -y -qq git
fi

# Backup
echo -e "${YELLOW}[1/4] Creating backup at $BACKUP_DIR${NC}"
cp -a "$ISPCONFIG_DIR" "$BACKUP_DIR"
echo -e "${GREEN}  Backup created.${NC}"

# Clone
echo -e "${YELLOW}[2/4] Downloading Zyntro Panel...${NC}"
rm -rf "$TMPDIR"
git clone --depth 1 --branch "$BRANCH" "$REPO" "$TMPDIR" 2>/dev/null
echo -e "${GREEN}  Downloaded.${NC}"

# Install
echo -e "${YELLOW}[3/4] Installing modified files...${NC}"

# Dashboard controller and templates
cp "$TMPDIR/interface/web/dashboard/dashboard.php" "$ISPCONFIG_DIR/dashboard/"
cp "$TMPDIR/interface/web/dashboard/templates/dashboard.htm" "$ISPCONFIG_DIR/dashboard/templates/"
cp "$TMPDIR/interface/web/dashboard/lib/lang/en.lng" "$ISPCONFIG_DIR/dashboard/lib/lang/"

# Dashlet files
cp "$TMPDIR/interface/web/dashboard/dashlets/databasequota.php" "$ISPCONFIG_DIR/dashboard/dashlets/"
cp "$TMPDIR/interface/web/dashboard/dashlets/templates/metrics.htm" "$ISPCONFIG_DIR/dashboard/dashlets/templates/"
cp "$TMPDIR/interface/web/dashboard/dashlets/templates/quota.htm" "$ISPCONFIG_DIR/dashboard/dashlets/templates/"
cp "$TMPDIR/interface/web/dashboard/dashlets/templates/mailquota.htm" "$ISPCONFIG_DIR/dashboard/dashlets/templates/"
cp "$TMPDIR/interface/web/dashboard/dashlets/templates/databasequota.htm" "$ISPCONFIG_DIR/dashboard/dashlets/templates/"

# Theme templates
cp "$TMPDIR/interface/web/themes/default/templates/main.tpl.htm" "$ISPCONFIG_DIR/themes/default/templates/"
cp "$TMPDIR/interface/web/themes/default/templates/topnav.tpl.htm" "$ISPCONFIG_DIR/themes/default/templates/"
cp "$TMPDIR/interface/web/themes/default/templates/sidenav.tpl.htm" "$ISPCONFIG_DIR/themes/default/templates/"

# Stylesheets
cp "$TMPDIR/interface/web/themes/default/assets/stylesheets/ispconfig.css" "$ISPCONFIG_DIR/themes/default/assets/stylesheets/"
cp "$TMPDIR/interface/web/themes/default/assets/stylesheets/responsive.css" "$ISPCONFIG_DIR/themes/default/assets/stylesheets/"
cp "$TMPDIR/interface/web/themes/default/assets/stylesheets/themes/default/theme.css" "$ISPCONFIG_DIR/themes/default/assets/stylesheets/themes/default/"
cp "$TMPDIR/interface/web/themes/default/assets/stylesheets/themes/dark/theme.css" "$ISPCONFIG_DIR/themes/default/assets/stylesheets/themes/dark/"

echo -e "${GREEN}  Files installed.${NC}"

# Fix permissions
echo -e "${YELLOW}[4/4] Fixing permissions...${NC}"
chown -R ispconfig:ispconfig "$ISPCONFIG_DIR/dashboard"
chown -R ispconfig:ispconfig "$ISPCONFIG_DIR/themes/default"
echo -e "${GREEN}  Permissions set.${NC}"

# Cleanup
rm -rf "$TMPDIR"

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Zyntro Panel installed successfully!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "  Clear your browser cache and refresh the panel."
echo ""
echo "  To rollback:"
echo "    cp -a $BACKUP_DIR/* $ISPCONFIG_DIR/"
echo "    chown -R ispconfig:ispconfig $ISPCONFIG_DIR/"
echo ""
