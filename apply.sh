#!/usr/bin/env bash
# Apply mac-like keyboard configuration on GNOME/Wayland.
# Tested on Fedora 44 Workstation with GNOME Classic on Wayland.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/.local/share/linux-keyboard-setup-backups"

mkdir -p "${BACKUP_DIR}"

echo "Backing up current settings to ${BACKUP_DIR}..."
dconf dump /org/gnome/desktop/input-sources/ > "${BACKUP_DIR}/input-sources-backup.dconf" || true
dconf dump /org/gnome/settings-daemon/plugins/media-keys/ > "${BACKUP_DIR}/media-keys-backup.dconf" || true
dconf dump /org/gnome/desktop/wm/keybindings/ > "${BACKUP_DIR}/wm-keybindings-backup.dconf" || true
dconf dump /org/gnome/shell/keybindings/ > "${BACKUP_DIR}/shell-keybindings-backup.dconf" || true
dconf dump /org/gnome/Ptyxis/ > "${BACKUP_DIR}/ptyxis-backup.dconf" || true

echo "Applying GNOME input settings..."
dconf load /org/gnome/desktop/input-sources/ < "${SCRIPT_DIR}/configs/gnome-input-sources.dconf"

echo "Applying GNOME custom shortcuts and window keybindings..."
dconf load /org/gnome/settings-daemon/plugins/media-keys/ < "${SCRIPT_DIR}/configs/gnome-media-keys.dconf"
dconf load /org/gnome/desktop/wm/keybindings/ < "${SCRIPT_DIR}/configs/gnome-wm-keybindings.dconf"
dconf load /org/gnome/shell/keybindings/ < "${SCRIPT_DIR}/configs/gnome-shell-keybindings.dconf"

echo "Clearing IBus triggers so Alt+Space can open GNOME search..."
gsettings set org.freedesktop.ibus.general.hotkey trigger "@as []" || true
gsettings set org.freedesktop.ibus.general.hotkey triggers "@as []" || true

echo "Applying Ptyxis terminal tab-switching shortcuts..."
dconf load /org/gnome/Ptyxis/ < "${SCRIPT_DIR}/configs/ptyxis.dconf"

echo "WezTerm tab-switching patch is available at:"
echo "  configs/wezterm-tab-switching.patch"
echo "Apply it manually with: cd ~/.config/wezterm && git apply /path/to/wezterm-tab-switching.patch"
echo ""
echo "Installing Firefox user.js..."
for profile_dir in "${HOME}/.mozilla/firefox"/*.default* "${HOME}/.config/mozilla/firefox"/*.default*; do
    if [[ -d "${profile_dir}" ]]; then
        cp "${SCRIPT_DIR}/configs/firefox-user.js" "${profile_dir}/user.js"
        echo "  -> ${profile_dir}/user.js"
    fi
done

echo ""
echo "==============================================================="
echo "Applied. Log out and back in for all changes to take full effect."
echo "Backups saved to: ${BACKUP_DIR}"
echo "Run ./revert.sh to undo."
echo "==============================================================="
