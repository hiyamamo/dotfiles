import sys
import os
import datetime

import pyauto
from keyhac import *


def configure(keymap):

    # --------------------------------------------------------------------
    # Basic settings
    keymap.editor = "notepad.exe"
    keymap.setFont( "MS Gothic", 12 )
    keymap.setTheme("black")

    # --------------------------------------------------------------------
    # Mac-like Emacs keybindings (global, with exclusions)
    if 1:
        # Apps to exclude (terminals that already have Emacs bindings)
        emacs_exclude_apps = [
            "wezterm-gui.exe",
            "wezterm.exe",
            "WindowsTerminal.exe",
            "cmd.exe",
            "powershell.exe",
            "pwsh.exe",
            "LeagueClientUx.exe",
            "League of Legends.exe",
            "Overwatch.exe",
        ]

        def is_emacs_target(wnd):
            exe_name = wnd.getProcessName()
            return exe_name.lower() not in [app.lower() for app in emacs_exclude_apps]

        keymap_emacs = keymap.defineWindowKeymap( check_func=is_emacs_target )

        # Cursor movement
        keymap_emacs[ "C-A" ] = "Home"                # Beginning of line
        keymap_emacs[ "C-E" ] = "End"                 # End of line
        keymap_emacs[ "C-F" ] = "Right"
        keymap_emacs[ "C-B" ] = "Left"
        keymap_emacs[ "C-N" ] = "Down"
        keymap_emacs[ "C-P" ] = "Up"

        # Text editing
        keymap_emacs[ "C-D" ] = "Delete"
        keymap_emacs[ "C-H" ] = "Back"               # Backspace
        keymap_emacs[ "C-K" ] = "S-End","C-X"        # Kill to end of line
        keymap_emacs[ "C-U" ] = "S-Home","C-X"       # Kill to beginning of line
        keymap_emacs[ "C-Y" ] = "C-V"                # Yank (paste)
        keymap_emacs[ "C-W" ] = "C-X"                # Cut

        # Transpose characters
        def command_TransposeChars():
            keymap.InputKeyCommand("S-Left", "C-X", "Right", "C-V")()
        keymap_emacs[ "C-T" ] = command_TransposeChars

        # Alt alternatives for Windows shortcuts (overridden by Emacs bindings)
        keymap_emacs[ "A-A" ] = "C-A"                # Select all
        keymap_emacs[ "A-C" ] = "C-C"                # Copy
        keymap_emacs[ "A-V" ] = "C-V"                # Paste
        keymap_emacs[ "A-Z" ] = "C-Z"                # Undo
        keymap_emacs[ "A-X" ] = "C-X"                # Cut
        keymap_emacs[ "A-S" ] = "C-S"                # Save
        keymap_emacs[ "A-F" ] = "C-F"                # Find
