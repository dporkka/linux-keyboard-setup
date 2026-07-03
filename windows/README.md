# Windows / WSL Setup

Windows does not use the same `gsettings`/`dconf` stack as GNOME, so the Linux configuration cannot be applied directly. Instead, use the AutoHotkey script on the Windows host to remap keys globally. Because WSL terminal and GUI applications receive keyboard input from Windows, the same AutoHotkey remap applies to them automatically.

## What is provided

- `keyboard-macos.ahk` — AutoHotkey v2 script that implements the macOS-like layout.
- `windows-terminal-shortcuts.json` — Windows Terminal keybindings to add tab switching on `Ctrl+1..9` (triggered by `Alt+1..9` when AutoHotkey is running).

## Install AutoHotkey v2

1. Download from <https://www.autohotkey.com/>.
2. Run the installer.
3. Make sure `.ahk` files open with AutoHotkey v2.

## Run the layout script

1. Double-click `keyboard-macos.ahk`.
2. A small tray icon appears. The remap is now active.

To start it automatically on login, create a shortcut to `keyboard-macos.ahk` and place it in:

```text
%AppData%\Microsoft\Windows\Start Menu\Programs\Startup
```

## What the script does

| Physical shortcut | Sent to Windows | Action |
|-------------------|-----------------|--------|
| `Caps Lock` | `Shift` | Additional Shift key |
| `Alt + C` / `V` / `X` | `Ctrl + C` / `V` / `X` | Copy / paste / cut |
| `Alt + Z` / `Y` | `Ctrl + Z` / `Y` | Undo / redo |
| `Alt + T` | `Ctrl + T` | New tab |
| `Alt + W` | `Ctrl + W` | Close tab |
| `Alt + 1..9` | `Ctrl + 1..9` | Switch to tab 1–9 |
| `Alt + F` | `Ctrl + F` | Find |
| `Alt + S` | `Ctrl + S` | Save |
| `Alt + Tab` | `Alt + Tab` | Windows task switcher (kept as-is) |
| `Ctrl + Tab` | `Alt + Tab` | Task switcher from the Ctrl position |
| `Ctrl + Space` | `Win + S` | Windows search / launcher |

## Limitations on Windows

- **Not a real modifier swap.** AutoHotkey remaps shortcuts one-by-one rather than swapping the modifier keys at the OS level. Some apps with raw keyboard input (certain games, remote-desktop clients) may bypass it.
- **System shortcuts cannot be overridden.** `Ctrl+Alt+Del`, `Win+L`, and other secure shortcuts remain unchanged.
- **Alt-key menu access.** Pressing `Alt` alone still activates window menus in many Windows apps.

## WSL terminal configuration

For a consistent tab-switching experience inside WSL, add the keybindings from `windows-terminal-shortcuts.json` to your Windows Terminal `settings.json`.

1. Open Windows Terminal.
2. Press `Ctrl + ,` (or `Ctrl + Shift + ,` if needed) to open `settings.json`.
3. Locate the `"actions"` array.
4. Merge the entries from `windows-terminal-shortcuts.json` into that array.
5. Save. The new bindings take effect immediately.

With AutoHotkey running, pressing `Alt + 1..9` inside Windows Terminal will switch WSL tabs.

## Advanced: registry-level key swap

If you prefer a lower-level remap that works everywhere (including games), you can use **SharpKeys** to swap `Left Alt` and `Left Ctrl` and map `Caps Lock` to `Shift` at the registry level. Note that this affects all users and cannot easily be toggled per-app.

- SharpKeys: <https://github.com/randyrants/sharpkeys>
- After exporting the registry mapping, reboot for changes to take effect.
