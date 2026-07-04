#Requires AutoHotkey v2.0
; macOS-like keyboard layout for Windows and WSL.
;
; This script makes the physical Alt key behave like macOS Cmd / Linux-primary-modifier
; for common application shortcuts, while keeping Alt+Tab as the Windows task switcher.
; It also maps Caps Lock to an additional Shift key.
;
; Install AutoHotkey v2 from https://www.autohotkey.com/, then double-click this file.
; To run it automatically at login, place a shortcut to this file in:
;   %AppData%\Microsoft\Windows\Start Menu\Programs\Startup

; ---------------------------------------------------------------------------
; Caps Lock -> additional Shift
; ---------------------------------------------------------------------------
CapsLock::Shift

; ---------------------------------------------------------------------------
; Physical Alt -> Ctrl for common app shortcuts
; ---------------------------------------------------------------------------
; Note: Alt+Tab and Alt+Shift+Tab are intentionally NOT remapped so the
; Windows task switcher still works from the Alt position.

; Editing / clipboard
!a::Send "^a"      ; Select all
!c::Send "^c"      ; Copy
!v::Send "^v"      ; Paste
!x::Send "^x"      ; Cut
!z::Send "^z"      ; Undo
!y::Send "^y"      ; Redo
!s::Send "^s"      ; Save
!f::Send "^f"      ; Find
!p::Send "^p"      ; Print

; Tabs (browsers, terminals, editors)
!t::Send "^t"      ; New tab
!w::Send "^w"      ; Close tab
!+t::Send "^+t"    ; Reopen closed tab
!r::Send "^r"      ; Reload
!l::Send "^l"      ; Focus address bar

; Tab switching with Alt+1..9 (like macOS Cmd+1..9)
!1::Send "^1"
!2::Send "^2"
!3::Send "^3"
!4::Send "^4"
!5::Send "^5"
!6::Send "^6"
!7::Send "^7"
!8::Send "^8"
!9::Send "^9"
!0::Send "^0"      ; Last tab in many apps

; Previous / next tab (works in browsers and Windows Terminal)
![::Send "^{PgUp}"
!]::Send "^{PgDn}"

; Window management inside apps
!n::Send "^n"      ; New window
!o::Send "^o"      ; Open file
!+n::Send "^+n"    ; New incognito/private window (browsers)

; ---------------------------------------------------------------------------
; Physical Ctrl -> Alt for system-level shortcuts
; ---------------------------------------------------------------------------
; This mirrors the Linux setup where physical Ctrl opens the task switcher.
^Tab::Send "!{Tab}"          ; Task switcher
^+Tab::Send "!+{Tab}"        ; Task switcher backward
^Space::Send "#{s}"          ; Windows search / launcher (Win+S)

; ---------------------------------------------------------------------------
; Optional: disable Ctrl+C/V so only Alt+C/V work for copy/paste.
; Uncomment the lines below if you want the pure macOS-style separation.
; ---------------------------------------------------------------------------
; ^c::Return
; ^v::Return
; ^x::Return

; ---------------------------------------------------------------------------
; Tray menu: reload / exit
; ---------------------------------------------------------------------------
#SingleInstance Force
TraySetIcon "shell32.dll", 21
A_TrayMenu.Insert "1&", "Reload script", (*) => Reload()
A_TrayMenu.Insert "2&", "Exit script", (*) => ExitApp()
