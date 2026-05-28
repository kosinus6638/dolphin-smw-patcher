#!/bin/bash
# SMW-Patcher: Patches a Super Mario World ROM with an IPS or BPS patch file.
# Called by the KDE Dolphin service menu with the patch file path(s) as arguments.
# Reads the clean ROM path from ~/.config/smw-patcher.conf (written by install.sh).

CONF="$HOME/.config/smw-patcher.conf"

if [[ ! -f "$CONF" ]]; then
    kdialog --title "SMW-Patcher" --error "Config file not found:\n$CONF\n\nPlease run install.sh first."
    exit 1
fi

# shellcheck source=/dev/null
source "$CONF"

if [[ -z "${CLEAN_ROM:-}" || ! -f "$CLEAN_ROM" ]]; then
    kdialog --title "SMW-Patcher" --error "Clean ROM not found:\n${CLEAN_ROM:-not set}\n\nPlease check the path in $CONF."
    exit 1
fi

if ! command -v flips &>/dev/null; then
    kdialog --title "SMW-Patcher" --error "flips not found in \$PATH.\n\nPlease run install.sh again."
    exit 1
fi

for PATCH in "$@"; do
    EXT="${PATCH##*.}"
    EXT_LOWER="${EXT,,}"

    if [[ "$EXT_LOWER" != "ips" && "$EXT_LOWER" != "bps" && "$EXT_LOWER" != "ups" ]]; then
        kdialog --title "SMW-Patcher" --error "Unsupported format: .$EXT\n\nOnly .ips, .bps and .ups are supported."
        continue
    fi

    DIR="$(dirname "$PATCH")"
    BASENAME="$(basename "$PATCH")"
    OUTPUT="$DIR/${BASENAME%.*}.sfc"

    if [[ -f "$OUTPUT" ]]; then
        kdialog --title "SMW-Patcher" --yesno "File already exists:\n$OUTPUT\n\nOverwrite?" || continue
    fi

    RESULT=$(flips --apply "$PATCH" "$CLEAN_ROM" "$OUTPUT" 2>&1)
    STATUS=$?

    if [[ $STATUS -eq 0 ]]; then
        kdialog --title "SMW-Patcher" --msgbox "Successfully patched:\n$OUTPUT"
    else
        rm -f "$OUTPUT"
        kdialog --title "SMW-Patcher" --error "Patching failed for:\n$(basename "$PATCH")\n\n$RESULT"
    fi
done
