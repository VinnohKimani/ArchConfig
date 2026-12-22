#!/usr/bin/env bash
# Restore Antigravity IDE and VS Code settings & extensions from ArchConfig/ide/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sync_ide() {
    local name="$1"
    local bin="$2"
    local settings_src="$3"
    local settings_dst="$4"
    local ext_list="$5"

    if ! command -v "$bin" >/dev/null 2>&1; then
        echo "[$name] '$bin' not found in PATH — skipping."
        return 0
    fi

    mkdir -p "$(dirname "$settings_dst")"
    cp "$settings_src" "$settings_dst"
    echo "[$name] Synced settings -> $settings_dst"

    local installed
    installed="$("$bin" --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]' || true)"

    while IFS= read -r ext; do
        [[ -z "$ext" || "$ext" == \#* ]] && continue
        if grep -qxF "${ext,,}" <<<"$installed"; then
            continue
        fi
        echo "[$name] Installing $ext ..."
        timeout 90 "$bin" --install-extension "$ext" || echo "[$name] WARN: failed to install $ext"
    done < "$ext_list"
}

sync_ide "Antigravity IDE" "antigravity-ide" \
    "$SCRIPT_DIR/antigravity-settings.json" \
    "$HOME/.config/Antigravity IDE/User/settings.json" \
    "$SCRIPT_DIR/antigravity-extensions.txt"

sync_ide "VS Code" "code" \
    "$SCRIPT_DIR/vscode-settings.json" \
    "$HOME/.config/Code/User/settings.json" \
    "$SCRIPT_DIR/vscode-extensions.txt"

echo "IDE sync complete."
