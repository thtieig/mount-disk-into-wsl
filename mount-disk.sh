#!/bin/bash

# Absolute path to the PowerShell script inside WSL
PS_SCRIPT="/home/$USER/scripts/mount-disk-into-wsl/manage-physical-disk.ps1"

# Check if script exists
if [[ ! -f "$PS_SCRIPT" ]]; then
    echo "❌ PowerShell script not found at $PS_SCRIPT"
    exit 1
fi

echo "🔐 This script requires administrator privileges to mount physical disks."
echo "💡 You will be prompted to allow PowerShell to run elevated."

# Convert WSL path to Windows path
WIN_PATH=$(wslpath -w "$PS_SCRIPT")

# Launch PowerShell elevated to run the script
powershell.exe -Command "Start-Process powershell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"$WIN_PATH\"' -Verb RunAs"
