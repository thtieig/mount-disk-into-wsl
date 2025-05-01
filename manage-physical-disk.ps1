# List all physical disks
$disks = Get-CimInstance -ClassName Win32_DiskDrive

Write-Host "`nAvailable Physical Drives:`n"
foreach ($disk in $disks) {
    Write-Host "$($disk.DeviceID) - $($disk.Model) - Size: $([math]::round($disk.Size / 1GB, 2)) GB"
}

# Ask for device to mount
$selection = Read-Host "`nEnter the PhysicalDrive number you want to MOUNT (e.g. 1 for \\.\PhysicalDrive1)"
$devicePath = "\\.\PhysicalDrive$selection"

# Confirm selection
Write-Host "`nYou selected: $devicePath"
$confirm = Read-Host "Type YES to confirm mounting this disk in WSL"

if ($confirm -eq "YES") {
    try {
        wsl --mount $devicePath --bare
        Write-Host "`n✅ Disk mounted successfully in WSL."
    } catch {
        Write-Host "`n❌ Failed to mount disk: $_"
        exit 1
    }

    # Offer unmount option
    $unmount = Read-Host "`nType UNMOUNT to safely detach the disk from WSL when you're done (or press Enter to skip)"
    if ($unmount -eq "UNMOUNT") {
        try {
            wsl --unmount $devicePath
            Write-Host "`n✅ Disk unmounted successfully."
        } catch {
            Write-Host "`n❌ Failed to unmount disk: $_"
        }
    } else {
        Write-Host "Disk is still mounted. Remember to unmount it later."
    }
} else {
    Write-Host "`nCancelled by user."
}
