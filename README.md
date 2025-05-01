# 🖴 mount-disk-into-wsl (BETA)

This tool helps you mount physical Windows disks directly into your WSL2 environment for tasks like using `gparted`, forensic analysis, or advanced partitioning from within Linux.

**CURRENT LIMITATIONS**
It works ONLY with *physical disks* and **NOT with USB/SSD**.  
Currently it has `~/scripts` folder hardcoded into the script (will work on this).  

---

## 📦 Project Structure

```
mount-disk-into-wsl/
├── mount-disk.sh                 # Bash wrapper for WSL use
├── manage-physical-disk.ps1      # PowerShell script (runs on Windows)
└── README.md
```

---

## 🚀 How It Works

1. Lists all physical disks attached to your Windows system.
2. Prompts you to select a disk to mount (bare, unformatted) into WSL.
3. Uses `wsl --mount` via PowerShell (admin).
4. Offers to unmount the disk when you're done.

---

## 🔧 Requirements

- Windows 11
- WSL2
- PowerShell
- Admin privileges

---

## 🛠️ Installation

Clone the repo inside your WSL2 home/scripts directory:

```bash
cd ~/scripts
git clone https://thtieig@bitbucket.org/thtieig/mount-disk-into-wsl.git
```

Make the wrapper executable:

```bash
chmod +x ~/scripts/mount-disk-into-wsl/mount-disk.sh
```

---

## ▶️ Usage

From your WSL terminal:

```bash
~/scripts/mount-disk-into-wsl/mount-disk.sh
```

You'll be prompted via a Windows admin window to confirm.

---

## ⚠️ Warnings

- Make sure you know **which disk** you're mounting — avoid mounting the one where Windows is installed.
- You can view disks with `lsblk` or `dmesg | tail` in WSL after mounting.
- Always unmount disks after use to avoid data corruption.

---

## 📋 License

MIT