#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== SMW-Patcher Installer ==="

# Create target directories if they don't exist
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.local/share/kio/servicemenus"
mkdir -p "$HOME/.local/share/mime/packages"

# Copy flips binary (not a symlink, so this survives moving the project directory)
if [[ ! -f "$SCRIPT_DIR/flips-linux/flips" ]]; then
    echo "ERROR: flips binary not found at flips-linux/flips."
    echo "Download Floating IPS from https://github.com/Alcaro/Flips"
    echo "and place the Linux binary at flips-linux/flips."
    exit 1
fi
echo "Installing flips to ~/.local/bin/flips ..."
cp "$SCRIPT_DIR/flips-linux/flips" "$HOME/.local/bin/flips"
chmod +x "$HOME/.local/bin/flips"

# Copy the patcher script
echo "Installing smw-patcher.sh to ~/.local/bin/ ..."
cp "$SCRIPT_DIR/smw-patcher.sh" "$HOME/.local/bin/smw-patcher.sh"
chmod +x "$HOME/.local/bin/smw-patcher.sh"

# Install the Dolphin service menu
# KDE Plasma requires the .desktop file to have the executable bit set, otherwise
# it shows "You are not authorized to execute this file."
echo "Installing Dolphin service menu ..."
cp "$SCRIPT_DIR/smw-patcher.desktop" "$HOME/.local/share/kio/servicemenus/smw-patcher.desktop"
chmod +x "$HOME/.local/share/kio/servicemenus/smw-patcher.desktop"

# Register MIME types for .ips and .bps so the service menu only appears for those files
echo "Registering MIME types ..."
cp "$SCRIPT_DIR/smw-patcher-mime.xml" "$HOME/.local/share/mime/packages/smw-patcher-mime.xml"
update-mime-database "$HOME/.local/share/mime"

# Configure the clean ROM path
CONF="$HOME/.config/smw-patcher.conf"
if [[ -f "$CONF" ]]; then
    # shellcheck source=/dev/null
    source "$CONF"
    echo ""
    echo "Existing config found. Current clean ROM path: $CLEAN_ROM"
    read -rp "Enter new path (leave empty to keep current): " NEW_ROM
    if [[ -n "$NEW_ROM" ]]; then
        CLEAN_ROM="$NEW_ROM"
    fi
else
    echo ""
    read -rp "Enter the path to your clean SMW ROM: " CLEAN_ROM
fi

if [[ ! -f "$CLEAN_ROM" ]]; then
    echo "WARNING: File not found: $CLEAN_ROM"
    echo "You can fix the path later by editing $CONF."
fi

echo "CLEAN_ROM=$CLEAN_ROM" > "$CONF"
echo "Config saved to $CONF."

# Rebuild KDE's service cache so Dolphin picks up the new menu entry immediately
echo "Rebuilding KDE service cache ..."
if command -v kbuildsycoca6 &>/dev/null; then
    kbuildsycoca6 --noincremental 2>/dev/null || true
elif command -v kbuildsycoca5 &>/dev/null; then
    kbuildsycoca5 --noincremental 2>/dev/null || true
fi

echo ""
echo "=== Installation complete ==="
echo "Right-click any .ips or .bps file in Dolphin to use 'Patch SMW ROM'."
