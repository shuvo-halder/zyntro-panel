#!/bin/bash
# Zyntro Panel - ISPConfig Dashboard Redesign Installer
# Installs ISPConfig (if not present) and applies the Zyntro dashboard theme.
#
# Fresh install (ISPConfig + Zyntro):
#   curl -sSL https://raw.githubusercontent.com/shuvo-halder/zyntro-panel/main/install-zyntro.sh | bash
#
# Theme-only (ISPConfig already installed):
#   curl -sSL https://raw.githubusercontent.com/shuvo-halder/zyntro-panel/main/install-zyntro.sh | bash -s -- --theme-only

set -e

REPO="https://github.com/shuvo-halder/zyntro-panel.git"
BRANCH="main"
TMPDIR="/tmp/zyntro-panel-$$"
ISPCONFIG_DIR="/usr/local/ispconfig/interface/web"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

THEME_ONLY=false
for arg in "$@"; do
    case "$arg" in
        --theme-only) THEME_ONLY=true ;;
    esac
done

echo ""
echo -e "${CYAN}============================================${NC}"
echo -e "${CYAN}  Zyntro Panel Installer${NC}"
echo -e "${CYAN}  ISPConfig + Modern Dashboard Redesign${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""

# ── Root check ──────────────────────────────────────────────────
if [ "$(id -u)" -ne 0 ]; then
    echo -e "${RED}Error: This script must be run as root.${NC}"
    exit 1
fi

# ── Step 1: ISPConfig installation ──────────────────────────────
if [ -d "$ISPCONFIG_DIR" ]; then
    echo -e "${GREEN}[✓] ISPConfig is already installed.${NC}"
elif [ "$THEME_ONLY" = true ]; then
    echo -e "${RED}Error: ISPConfig not found at $ISPCONFIG_DIR${NC}"
    echo "  Run without --theme-only for a full install, or install ISPConfig first."
    exit 1
else
    echo -e "${YELLOW}[1/3] ISPConfig not found — installing via official installer...${NC}"
    echo ""
    echo "  This will install ISPConfig 3 with all required services."
    echo "  The official ISPConfig auto-installer will run now."
    echo "  It may take 10-30 minutes depending on your server."
    echo ""

    # Check wget/curl for the official installer
    if command -v wget &> /dev/null; then
        wget -O - https://get.ispconfig.org 2>/dev/null | sh
    elif command -v curl &> /dev/null; then
        curl -sSL https://get.ispconfig.org | sh
    else
        echo -e "${YELLOW}  Installing wget...${NC}"
        apt-get update -qq && apt-get install -y -qq wget
        wget -O - https://get.ispconfig.org 2>/dev/null | sh
    fi

    # Verify installation succeeded
    if [ ! -d "$ISPCONFIG_DIR" ]; then
        echo -e "${RED}Error: ISPConfig installation failed — $ISPCONFIG_DIR not found.${NC}"
        echo "  Please install ISPConfig manually first, then re-run this script."
        exit 1
    fi

    echo ""
    echo -e "${GREEN}[✓] ISPConfig installed successfully.${NC}"
    echo ""
fi

# ── Step 2: Zyntro theme installation ──────────────────────────
BACKUP_DIR="/usr/local/ispconfig/interface/web-backup-$(date +%Y%m%d%H%M%S)"

# Check git
if ! command -v git &> /dev/null; then
    echo -e "${YELLOW}  Installing git...${NC}"
    apt-get update -qq && apt-get install -y -qq git
fi

# Backup existing web interface
echo -e "${YELLOW}[2/3] Backing up current interface to:${NC}"
echo "       $BACKUP_DIR"
cp -a "$ISPCONFIG_DIR" "$BACKUP_DIR"
echo -e "${GREEN}  Backup created.${NC}"

# Clone repo
echo -e "${YELLOW}[3/3] Downloading and applying Zyntro theme...${NC}"
rm -rf "$TMPDIR"
git clone --depth 1 --branch "$BRANCH" "$REPO" "$TMPDIR" 2>/dev/null

# ── Copy modified files ─────────────────────────────────────────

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

echo -e "${GREEN}  Theme files installed.${NC}"

# Fix permissions
chown -R ispconfig:ispconfig "$ISPCONFIG_DIR/dashboard"
chown -R ispconfig:ispconfig "$ISPCONFIG_DIR/themes/default"
echo -e "${GREEN}  Permissions set.${NC}"

# Cleanup
rm -rf "$TMPDIR"

# ── Done ────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Zyntro Panel installed successfully! 🎉${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "  Open your panel in the browser and clear cache."
echo "  Dark mode toggle is in the top-right header bar."
echo ""
echo -e "  ${CYAN}Rollback theme:${NC}"
echo "    cp -a $BACKUP_DIR/* $ISPCONFIG_DIR/"
echo "    chown -R ispconfig:ispconfig $ISPCONFIG_DIR/"
echo ""
