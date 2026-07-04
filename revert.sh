#!/usr/bin/env bash
# Revert keyboard settings to the state before the mac-like swap.
set -euo pipefail

BACKUP_DIR="${HOME}/.local/share/linux-keyboard-setup-backups"

echo "Reverting keyboard settings..."

# Clear xkb options (Alt/Ctrl swap + Caps Lock mapping)
gsettings set org.gnome.desktop.input-sources xkb-options "@as []"

# Remove custom app-launcher and search keybindings
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "@as []"

# Restore GNOME settings from backups if they exist.
if [[ -f "${BACKUP_DIR}/input-sources-backup.dconf" ]]; then
    dconf load /org/gnome/desktop/input-sources/ < "${BACKUP_DIR}/input-sources-backup.dconf"
fi
if [[ -f "${BACKUP_DIR}/wm-keybindings-backup.dconf" ]]; then
    dconf load /org/gnome/desktop/wm/keybindings/ < "${BACKUP_DIR}/wm-keybindings-backup.dconf"
fi

# Restore IBus input-method triggers (we cleared them for Alt+Space launcher).
gsettings set org.freedesktop.ibus.general.hotkey trigger "['Control+space', 'Zenkaku_Hankaku', 'Alt+Kanji', 'Alt+grave', 'Hangul', 'Alt+Release+Alt_R']"
gsettings set org.freedesktop.ibus.general.hotkey triggers "['<Super>space']"

# Restore GNOME dock Super+number shortcuts.
for i in 1 2 3 4 5 6 7 8 9; do
    gsettings set org.gnome.shell.keybindings "switch-to-application-${i}" "['<Super>${i}']"
done

# Restore Ptyxis default Alt+number tab switching.
for i in 1 2 3 4 5 6 7 8 9; do
    gsettings set org.gnome.Ptyxis.Shortcuts "focus-tab-${i}" "<alt>${i}"
done
gsettings set org.gnome.Ptyxis.Shortcuts focus-tab-10 "<alt>0"

# Restore WezTerm keys.lua from git if it is a git repo.
if [[ -d "${HOME}/.config/wezterm/.git" ]]; then
    (cd "${HOME}/.config/wezterm" && git checkout -- keys.lua)
fi

echo "Revert complete. You may need to log out and back in for full effect."
