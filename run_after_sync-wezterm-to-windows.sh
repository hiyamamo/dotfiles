#!/bin/bash
# Sync wezterm config to Windows side (for WSL2 environment)

# Only run on WSL2
if [[ ! -f /proc/sys/fs/binfmt_misc/WSLInterop ]]; then
  exit 0
fi

# Get Windows username
WIN_USER=$(/mnt/c/Windows/System32/cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
WIN_WEZTERM_DIR="/mnt/c/Users/$WIN_USER/.config/wezterm"

# Create directory if needed (remove broken symlink first)
if [[ -L "$WIN_WEZTERM_DIR" ]]; then
  rm "$WIN_WEZTERM_DIR"
fi
mkdir -p "$WIN_WEZTERM_DIR"

# Copy wezterm config files
cp ~/.config/wezterm/*.lua "$WIN_WEZTERM_DIR/"

echo "Synced wezterm config to $WIN_WEZTERM_DIR"
