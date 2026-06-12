#!/bin/sh
# Installer for the zen-new-window-space AutoConfig mod.
# Run with sudo. See README.md for details.
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
HOOK_PATH=/etc/pacman.d/hooks/zen-new-window-space.hook
STAGE_DIR=/usr/local/share/zen-new-window-space

find_zen_dir() {
    for d in /opt/zen-browser-bin /opt/zen-browser /opt/zen-twilight-bin \
             /usr/lib/zen-browser /usr/lib64/zen-browser; do
        if [ -d "$d" ]; then
            echo "$d"
            return 0
        fi
    done
    return 1
}

ZEN_DIR="${ZEN_DIR:-$(find_zen_dir || true)}"
if [ -z "$ZEN_DIR" ] || [ ! -d "$ZEN_DIR" ]; then
    echo "error: could not find the Zen install directory." >&2
    echo "Set it explicitly: sudo ZEN_DIR=/path/to/zen ./install.sh" >&2
    exit 1
fi

install_mod() {
    install -m644 "$HERE/zen-mods.cfg" "$ZEN_DIR/zen-mods.cfg"
    install -Dm644 "$HERE/zz-zen-mods-prefs.js" \
        "$ZEN_DIR/defaults/pref/zz-zen-mods-prefs.js"
    echo "Installed into $ZEN_DIR. Fully restart Zen to load the mod."
}

install_hook() {
    install -Dm644 "$HERE/zen-mods.cfg" "$STAGE_DIR/zen-mods.cfg"
    install -Dm644 "$HERE/zz-zen-mods-prefs.js" "$STAGE_DIR/zz-zen-mods-prefs.js"
    mkdir -p "$(dirname "$HOOK_PATH")"
    cat > "$HOOK_PATH" <<EOF
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = zen-browser-bin
Target = zen-browser
Target = zen-twilight-bin

[Action]
Description = Re-installing zen-new-window-space AutoConfig mod...
When = PostTransaction
Exec = /usr/bin/sh -c 'install -m644 $STAGE_DIR/zen-mods.cfg $ZEN_DIR/zen-mods.cfg && install -Dm644 $STAGE_DIR/zz-zen-mods-prefs.js $ZEN_DIR/defaults/pref/zz-zen-mods-prefs.js'
EOF
    echo "Installed pacman hook at $HOOK_PATH (re-applies the mod after Zen updates)."
}

uninstall() {
    rm -f "$ZEN_DIR/zen-mods.cfg" "$ZEN_DIR/defaults/pref/zz-zen-mods-prefs.js"
    rm -f "$HOOK_PATH"
    rm -rf "$STAGE_DIR"
    echo "Uninstalled. Fully restart Zen."
}

case "${1:-}" in
    "")          install_mod ;;
    --hook)      install_mod; install_hook ;;
    --uninstall) uninstall ;;
    *)
        echo "usage: sudo ./install.sh [--hook|--uninstall]" >&2
        exit 2
        ;;
esac
