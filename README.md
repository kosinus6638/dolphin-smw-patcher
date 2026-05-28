# SMW-Patcher

A KDE Dolphin right-click integration for patching Super Mario World ROMs with IPS, BPS, or UPS patch files.

## Prerequisites

**flips** — the patcher binary is not included in this repository. Download Floating IPS from:
https://github.com/Alcaro/Flips

Place the Linux binary at `flips-linux/flips` inside this directory before running the installer.

**Clean SMW ROM** — you need a clean, unmodified Super Mario World ROM (`.sfc`). This is not provided here; you must obtain it yourself. The installer will ask for its path.

**KDE / Dolphin** — this integration is built for the KDE Plasma desktop and the Dolphin file manager. `kdialog` must be available (it is pre-installed on KDE).

## Installation

```bash
./install.sh
```

The installer will:
- Copy the `flips` binary to `~/.local/bin/`
- Install the patcher script to `~/.local/bin/`
- Register `.ips`, `.bps` and `.ups` as MIME types
- Add the right-click entry to Dolphin
- Ask for the path to your clean SMW ROM and save it to `~/.config/smw-patcher.conf`

## Usage

Right-click any `.ips`, `.bps`, or `.ups` file in Dolphin and select **Patch SMW ROM**. The patched ROM will be saved in the same folder as the patch file, with the same name and a `.sfc` extension.

## Uninstallation

```bash
./uninstall.sh
```

## Configuration

The path to the clean ROM is stored in `~/.config/smw-patcher.conf`:

```
CLEAN_ROM=/path/to/your/clean.sfc
```

You can edit this file directly or re-run `install.sh` to change it.

## Moving the project directory

Since the `flips` binary is copied (not symlinked) during installation, moving this directory will not break anything. Simply run `./install.sh` again from the new location to update the installed files.
