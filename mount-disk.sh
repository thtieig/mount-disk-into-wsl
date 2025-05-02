#!/bin/bash
#
# mount-disk.sh
#
# Bash wrapper to run the accompanying PowerShell script (mount-disk.ps1)
# with elevated privileges in a new Administrator PowerShell window from WSL2.
#
# Usage:
#   ./mount-disk.sh
#
# Requirements:
# - WSL2 with Debian
# - Windows PowerShell installed
# - This script and mount-disk.ps1 must be in the same directory

# Resolve the directory of this script (even if symlinked)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Name of the PowerShell script to run (adjust if needed)
PS1_SCRIPT="mount-disk.ps1"

# Full path to the .ps1 script
WSL_PATH="$SCRIPT_DIR/$PS1_SCRIPT"

# Convert to Windows-style path
WIN_PATH=$(wslpath -w "$WSL_PATH")

# PowerShell command to launch as Administrator in a new window
CMD="Start-Process powershell -Verb runAs -ArgumentList '-NoExit','-ExecutionPolicy','Bypass','-File','\"$WIN_PATH\"'"

# Run it from WSL
powershell.exe -NoProfile -Command "$CMD"
