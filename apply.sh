#!/usr/bin/env bash
# Apply mac-like keyboard configuration on GNOME.
# Tested on Fedora 44 Workstation (GNOME Classic on Wayland).
# Also supports Ubuntu, Debian, Arch Linux, and other GNOME-based distributions.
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

# Use the first available terminal for the Super+Return launcher.
TERMINAL_CMD=""
for term in ptyxis gnome-terminal kgx alacritty wezterm; do
    if command -v "${term}" >/dev/null 2>&1; then
        TERMINAL_CMD="${term}"
        break
    fi
done
if [[ -n "${TERMINAL_CMD}" ]]; then
    echo "Setting terminal launcher to: ${TERMINAL_CMD}"
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ command "${TERMINAL_CMD}"
else
    echo "Warning: no supported terminal found. Super+Return launcher may not work."
fi

# Use the first available editor for the Super+E launcher.
EDITOR_CMD=""
for ed in zed code gnome-text-editor gedit nvim; do
    if command -v "${ed}" >/dev/null 2>&1; then
        EDITOR_CMD="${ed}"
        break
    fi
done
if [[ -n "${EDITOR_CMD}" ]]; then
    echo "Setting editor launcher to: ${EDITOR_CMD}"
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ command "${EDITOR_CMD}"
else
    echo "Warning: no supported editor found. Super+E launcher may not work."
fi

echo "Clearing IBus triggers so Alt+Space can open GNOME search..."
gsettings set org.freedesktop.ibus.general.hotkey trigger "@as []" || true
gsettings set org.freedesktop.ibus.general.hotkey triggers "@as []" || true

if command -v ptyxis >/dev/null 2>&1; then
    echo "Applying Ptyxis terminal tab-switching shortcuts..."
    dconf load /org/gnome/Ptyxis/ < "${SCRIPT_DIR}/configs/ptyxis.dconf"
else
    echo "Ptyxis not installed; skipping Ptyxis tab-switching config."
fi

echo "WezTerm tab-switching patch is available at:"
echo "  configs/wezterm-tab-switching.patch"
echo "Apply it manually with: cd ~/.config/wezterm && git apply /path/to/wezterm-tab-switching.patch"
echo ""
if command -v keyd >/dev/null 2>&1; then
    echo "keyd is installed. To enable Alt+[ / Alt+] tab navigation, copy the config:"
    echo "  sudo install -Dm644 ${SCRIPT_DIR}/configs/keyd.conf /etc/keyd/default.conf"
    echo "  sudo keyd reload"
else
    echo "keyd is not installed; Alt+[ / Alt+] browser tab navigation will not work."
    echo "See README.md for keyd installation instructions."
fi
echo ""
echo "Installing Firefox user.js..."
for profile_dir in \
    "${HOME}/.mozilla/firefox"/*.default* \
    "${HOME}/.config/mozilla/firefox"/*.default* \
    "${HOME}/snap/firefox/common/.mozilla/firefox"/*.default* \
    "${HOME}/.var/org.mozilla.firefox/.mozilla/firefox"/*.default*; do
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
