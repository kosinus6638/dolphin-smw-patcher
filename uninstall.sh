#!/bin/bash

echo "=== SMW-Patcher Uninstaller ==="

rm -f "$HOME/.local/bin/flips"
echo "Removed: ~/.local/bin/flips"

rm -f "$HOME/.local/bin/smw-patcher.sh"
echo "Removed: ~/.local/bin/smw-patcher.sh"

rm -f "$HOME/.local/share/kio/servicemenus/smw-patcher.desktop"
echo "Removed: ~/.local/share/kio/servicemenus/smw-patcher.desktop"

rm -f "$HOME/.local/share/mime/packages/smw-patcher-mime.xml"
update-mime-database "$HOME/.local/share/mime" 2>/dev/null || true
echo "Removed: MIME type definitions"

read -rp "Also delete config file ~/.config/smw-patcher.conf? [y/N] " DEL_CONF
if [[ "$DEL_CONF" =~ ^[yY]$ ]]; then
    rm -f "$HOME/.config/smw-patcher.conf"
    echo "Removed: ~/.config/smw-patcher.conf"
fi

if command -v kbuildsycoca6 &>/dev/null; then
    kbuildsycoca6 --noincremental 2>/dev/null || true
elif command -v kbuildsycoca5 &>/dev/null; then
    kbuildsycoca5 --noincremental 2>/dev/null || true
fi

echo ""
echo "=== Uninstall complete ==="
