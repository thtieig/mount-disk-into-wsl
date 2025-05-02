# WSL Device Manager
# A script to manage USB and physical disk attachments to WSL distributions
# Author: Claude, OpenAI, IONOS LLama 3.3, Chris
# Date: 02/05/2025

#Requires -RunAsAdministrator

$Title = "WSL Device Manager"

function Start-WSLDistributionIfNeeded {
    param (
        [string]$DistroName
    )
    
    Write-Host "Checking if $DistroName is running..." -ForegroundColor Cyan
    
    # Get the list of running WSL distributions
    $runningDistros = (wsl --list --running) -split "`n" | Where-Object { $_ -ne "" -and $_ -notmatch "^$" }
    
    # Clean up the distribution names for proper comparison
    $runningDistroNames = @()
    foreach ($rawDistro in $runningDistros) {
        # Skip the header line in the output
        if ($rawDistro -match "WSL Distributions" -or $rawDistro -match "NAME" -or $rawDistro -match "STATE" -or $rawDistro -match "VERSION") {
            continue
        }
        
        # Sanitise each entry by removing any null characters and trimming whitespace
        $cleanName = ($rawDistro -replace "`0", "").Trim()
        # Extract just the distro name from potential additional columns
        if ($cleanName -match "^(\S+)") {
            $cleanName = $matches[1]
            $runningDistroNames += $cleanName
        }
    }
    
    # Compare with the target distribution name
    $isRunning = $runningDistroNames -contains $DistroName
    
    if (-not $isRunning) {
        Write-Host "$DistroName seems currently NOT running. Starting WSL distribution..." -ForegroundColor Yellow

        # Open WSL distro in separate window and continue
        Start-Process -FilePath "wsl" -ArgumentList @("~", "-d", $DistroName) 
        
        # Give the WSL distribution some time to start
        Start-Sleep -Seconds 5
        
    } else {
        Write-Host "WSL distribution $DistroName is already running." -ForegroundColor Green
    }
}
function Get-WSLDistribution {
    # Get the list of installed WSL distributions
    $wslDistros = (wsl --list --quiet) -split "`n" | Where-Object { $_ -ne "" -and $_ -notmatch "^$" }

    # Check if there are any installed distributions
    if ($null -eq $wslDistros -or $wslDistros.Count -eq 0) {
        Write-Host "No WSL distributions found!" -ForegroundColor Red
        return $null
    }

    # Display the available distributions
    Write-Host "Available WSL distributions:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $wslDistros.Count; $i++) {
        # Sanitize each entry by removing any null characters
        $cleanName = $wslDistros[$i] -replace "`0", "".Trim()
        Write-Host "[$i] $cleanName"
    }
    Write-Host ""

    # Ask the user to select a distribution
    while ($true) {
        $selection = Read-Host "Enter the number of the WSL distribution to use"
        if ($selection -match '^\d+$' -and [int]$selection -ge 0 -and [int]$selection -lt $wslDistros.Count) {
            $raw = $wslDistros[[int]$selection]
            # Remove any null characters and trim whitespace
            $selectedDistro = ($raw -replace "`0", "").Trim()
            Write-Host "Selected distribution: $selectedDistro" -ForegroundColor Green

            # Check if the selected distribution is running, and start it if not
            Start-WSLDistributionIfNeeded -DistroName $selectedDistro

            return $selectedDistro
        }
        else {
            Write-Host "Invalid selection. Please try again." -ForegroundColor Yellow
        }
    }
}


function Get-PhysicalDisks {
    Write-Host "Fetching list of available physical disks..." -ForegroundColor Cyan
    
    # Get all physical disks using CIM
    $diskCommand = "Get-CimInstance -Query 'SELECT * FROM Win32_DiskDrive'"
    Write-Host "Executing command: $diskCommand" -ForegroundColor Yellow
    $disks = Invoke-Expression $diskCommand
    
    if ($null -eq $disks -or $disks.Count -eq 0) {
        Write-Host "No physical disks found!" -ForegroundColor Red
        return $null
    }
    
    # Display the available disks with more detailed information
    Write-Host "Available physical disks:" -ForegroundColor Cyan
    $disks | ForEach-Object {
        $sizeinGB = [math]::Round($_.Size / 1GB, 2)
        $diskIndex = $_.DeviceID -replace '\\\\\.\\PHYSICALDRIVE', ''
        
        Write-Host "Disk $diskIndex`: $($_.Model) - $sizeinGB GB - $($_.Status)"
        Write-Host "  Interface: $($_.InterfaceType) | Serial: $($_.SerialNumber) | Partitions: $($_.Partitions)"
    }
    Write-Host ""
    
    # Ask the user to select a disk
    while ($true) {
        $selection = Read-Host "Enter the disk number to mount"
        
        if ($selection -match '^\d+$' -and ($disks | Where-Object { $_.DeviceID -eq "\\.\PHYSICALDRIVE$selection" })) {
            return [int]$selection
        }
        else {
            Write-Host "Invalid disk number. Please try again." -ForegroundColor Yellow
        }
    }
}

function Get-USBDevices {
    Write-Host "Fetching list of available USB devices..." -ForegroundColor Cyan
    
    # List the USB devices
    try {
        $usbCommand = "usbipd list"
        Write-Host "Executing command: $usbCommand" -ForegroundColor Yellow
        $usbDeviceLines = (Invoke-Expression $usbCommand) -split "`n" | Where-Object { $_ -match "^\d+-\d+" }
        
        if ($null -eq $usbDeviceLines -or $usbDeviceLines.Count -eq 0) {
            Write-Host "No USB devices found!" -ForegroundColor Red
            return $null
        }
        
        # Create a more structured representation of devices
        $usbDevices = @()
        foreach ($line in $usbDeviceLines) {
            # Extract the BusID which should be at the beginning of the line (e.g., "1-2")
            if ($line -match '^(\d+-\d+)') {
                $busID = $matches[1]
                $usbDevices += [PSCustomObject]@{
                    BusID = $busID
                    Description = $line
                }
            }
        }
        
        # Display the available USB devices
        Write-Host "Available USB devices:" -ForegroundColor Cyan
        for ($i = 0; $i -lt $usbDevices.Count; $i++) {
            Write-Host "[$i] $($usbDevices[$i].Description)"
        }
        Write-Host ""
        
        # Ask the user to select a USB device
        while ($true) {
            $selection = Read-Host "Enter the number of the USB device to attach"
            
            if ($selection -match '^\d+$' -and [int]$selection -ge 0 -and [int]$selection -lt $usbDevices.Count) {
                $selectedDevice = $usbDevices[[int]$selection]
                Write-Host "Selected USB device: $($selectedDevice.Description)" -ForegroundColor Green
                Write-Host "BusID: $($selectedDevice.BusID)" -ForegroundColor Green
                return $selectedDevice.BusID
            }
            else {
                Write-Host "Invalid selection. Please try again." -ForegroundColor Yellow
            }
        }
    }
    catch {
        Write-Host "Error listing USB devices. Is usbipd installed?" -ForegroundColor Red
        Write-Host "Error: $_" -ForegroundColor Red
        return $null
    }
}

function Attach-Device {
    # Ask for the device type
    Write-Host "Device Types:" -ForegroundColor Cyan
    Write-Host "[1] USB device"
    Write-Host "[2] Physical disk"
    Write-Host ""

    while ($true) {
        $deviceType = Read-Host "What type of device are you connecting? (1/2)"

        if ($deviceType -eq "1" -or $deviceType -eq "2") {
            break
        } else {
            Write-Host "Invalid selection. Please enter 1 or 2." -ForegroundColor Yellow
        }
    }

    # Get the WSL distribution
    $wslDistro = Get-WSLDistribution
    if ($null -eq $wslDistro) {
        return
    }

    # Process based on the device type
    if ($deviceType -eq "1") {
        # USB device
        $busID = Get-USBDevices

        if ($null -eq $busID) {
            return
        }

        try {
            # Bind the USB device to WSL
            $bindCommand = "usbipd bind --busid '$busID'"
            Write-Host "Executing command: $bindCommand" -ForegroundColor Yellow
            $bindResult = Invoke-Expression $bindCommand
            Write-Host $bindResult -ForegroundColor Green

            # Attach the USB device to the WSL distribution
            $attachCommand = "usbipd attach --busid '$busID' --wsl $wslDistro"
            Write-Host "Executing command: $attachCommand" -ForegroundColor Yellow
            $attachResult = Invoke-Expression $attachCommand
            Write-Host $attachResult -ForegroundColor Green

            Write-Host "USB device successfully attached to $wslDistro." -ForegroundColor Green
            
            # Here you can pause and wait for confirmation to unmount
            $confirmation = Read-Host "Press 'Y' to confirm unmounting the USB device $busID or any other key to cancel"
            if ($confirmation -eq 'Y') {
                Detach-Device -DeviceType "1" -BusID $busID
            }
        }
        catch {
            Write-Host "Error attaching USB device." -ForegroundColor Red
            Write-Host "Error: $_" -ForegroundColor Red
        }
    }
    elseif ($deviceType -eq "2") {
        # Physical disk
        $diskNumber = Get-PhysicalDisks

        if ($null -eq $diskNumber) {
            return
        }

        try {
            # Bring the disk offline, if online
            $disk = Get-Disk -Number $diskNumber
            if (-not $disk.IsOffline) {
                Write-Host "Bringing disk $diskNumber offline..." -ForegroundColor Cyan
                Set-Disk -Number $diskNumber -IsOffline $true
                Write-Host "Disk $diskNumber is now offline." -ForegroundColor Green
            }
            
            # Mount the physical disk to WSL - NEW APPROACH
            Write-Host "Mounting physical disk $diskNumber to WSL distribution $wslDistro..." -ForegroundColor Cyan

            # Create a temporary batch file that contains exactly the command we want to run
            $tempBatchFile = [System.IO.Path]::GetTempFileName() + ".bat"
            $mountCommand = "wsl -d $wslDistro --mount \\.\PHYSICALDRIVE$diskNumber --bare"
            Set-Content -Path $tempBatchFile -Value $mountCommand -Encoding ASCII

            Write-Host "Executing command via batch file: $mountCommand" -ForegroundColor Yellow

            # Execute the batch file and wait for it to complete
            $process = Start-Process -FilePath $tempBatchFile -Wait -PassThru -NoNewWindow

            # Check the result
            if ($process.ExitCode -eq 0) {
                Write-Host "Physical disk $diskNumber successfully mounted to $wslDistro." -ForegroundColor Green
            } else {
                Write-Host "Failed to mount physical disk $diskNumber to $wslDistro." -ForegroundColor Red
                Write-Host "Error code: $($process.ExitCode)" -ForegroundColor Red
            }

            # Clean up the temporary batch file
            Remove-Item -Path $tempBatchFile -Force
            
            # Here you can pause and wait for confirmation to unmount
            $confirmation = Read-Host "Press 'Y' to confirm unmounting the physical disk $diskNumber or any other key to cancel"
            if ($confirmation -eq 'Y') {
                Detach-Device -DeviceType "2" -DiskNumber $diskNumber
            }
        }
        catch {
            Write-Host "Error mounting physical disk." -ForegroundColor Red
            Write-Host "Error: $_" -ForegroundColor Red
        }
    }
}
function Detach-Device {
    param (
        [string]$DeviceType,
        [string]$BusID = $null,
        [string]$DiskNumber = $null
    )

    if ($DeviceType -eq "1") {
        # Detach USB device
        if (-not $BusID) {
            Write-Host "No BusID provided, unable to detach USB device." -ForegroundColor Red
            return
        }

        try {
            $detachCommand = "usbipd detach --busid $BusID"
            Write-Host "Executing command: $detachCommand" -ForegroundColor Yellow
            $detachResult = Invoke-Expression $detachCommand
            Write-Host $detachResult -ForegroundColor Green

            # Pause 2 seconds before unbinding
            Write-Host "Waiting 2 seconds before unbinding..." -ForegroundColor Cyan
            Start-Sleep -Seconds 2

            $unbindCommand = "usbipd unbind --busid $BusID"
            Write-Host "Executing command: $unbindCommand" -ForegroundColor Yellow
            $unbindResult = Invoke-Expression $unbindCommand
            Write-Host $unbindResult -ForegroundColor Green

            Write-Host "USB device successfully detached." -ForegroundColor Green
        }
        catch {
            Write-Host "Error detaching USB device." -ForegroundColor Red
            Write-Host "Error: $_" -ForegroundColor Red
        }
    }
    elseif ($DeviceType -eq "2") {
        # Unmount physical disk
        if (-not $DiskNumber) {
            Write-Host "No DiskNumber provided, unable to unmount physical disk." -ForegroundColor Red
            return
        }

        try {
            # Execute the unmount command directly
            $unmountCommand = "wsl --unmount \\.\PHYSICALDRIVE$DiskNumber"
            Write-Host "Executing command: $unmountCommand" -ForegroundColor Yellow
            
            $output = Invoke-Expression $unmountCommand 2>&1
            
            if ($LASTEXITCODE -eq 0 -or $null -eq $LASTEXITCODE) {
                Write-Host "Physical disk $DiskNumber successfully unmounted." -ForegroundColor Green
                if ($output) {
                    Write-Host "Command output: $output" -ForegroundColor Cyan
                }

            # Bring the disk back online
            $disk = Get-Disk -Number $DiskNumber
            if ($disk.IsOffline) {
                Write-Host "Bringing disk $DiskNumber back online..." -ForegroundColor Cyan
                Set-Disk -Number $DiskNumber -IsOffline $false
                Write-Host "Disk $DiskNumber is now ONLINE." -ForegroundColor Green
            }


            } else {
                Write-Host "Failed to unmount physical disk $DiskNumber." -ForegroundColor Red
                Write-Host "Error code: $LASTEXITCODE" -ForegroundColor Red
                if ($output) {
                    Write-Host "Error details: $output" -ForegroundColor Red
                }
            }
        }
        catch {
            Write-Host "Error unmounting physical disk." -ForegroundColor Red
            Write-Host "Error: $_" -ForegroundColor Red
        }
    }
}

# Main script execution starts here
Clear-Host
Write-Host "================ $Title ================"
Write-Host ""

try {
    $isAdmin = (New-Object Security.Principal.WindowsPrincipal(
        [Security.Principal.WindowsIdentity]::GetCurrent()
    )).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    if (-not $isAdmin) {
        Write-Host "This script requires administrator privileges. Please run as administrator." -ForegroundColor Red
        exit
    }

    # Ensure usbipd is installed
    try { Get-Command usbipd -ErrorAction Stop | Out-Null }
    catch {
        Write-Host "ERROR: The 'usbipd' command was not found." -ForegroundColor Red
        Write-Host "Please install the usbipd-win tool from: https://github.com/dorssel/usbipd-win/releases" -ForegroundColor Yellow
        Read-Host "Press Enter to exit"
        exit
    }

    Attach-Device
}
catch {
    Write-Host "An unexpected error occurred:" -ForegroundColor Red
    Write-Host $_ -ForegroundColor Red
    Read-Host "Press Enter to exit"
}