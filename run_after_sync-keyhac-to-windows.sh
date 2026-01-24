#!/bin/bash
# Sync keyhac config to Windows side (for WSL2 environment)

# Only run on WSL2
if [[ ! -f /proc/sys/fs/binfmt_misc/WSLInterop ]]; then
  exit 0
fi

# Get Windows username
WIN_USER=$(/mnt/c/Windows/System32/cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
WIN_KEYHAC_DIR="/mnt/c/Users/$WIN_USER/AppData/Roaming/Keyhac"

# Create directory if needed
mkdir -p "$WIN_KEYHAC_DIR"

# Copy keyhac config files
cp ~/.config/keyhac/config.py "$WIN_KEYHAC_DIR/"

echo "Synced keyhac config to $WIN_KEYHAC_DIR"
