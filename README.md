# WSL Device Manager

A PowerShell script to easily manage USB and physical disk attachments to Windows Subsystem for Linux (WSL) distributions.  
Manual instructions and more explanations are available [here](https://blog.tian.it/mount-access-physical-disks-and-usb-devices-into-wsl2/).  

## Overview

WSL Device Manager provides a user-friendly interface to:
- Mount physical disks to WSL distributions
- Attach USB devices to WSL distributions
- Detach/unmount devices when no longer needed

This tool simplifies the process of working with external storage and USB devices in WSL environments, especially useful for developers, system administrators, and power users who frequently need to access external devices from within their Linux subsystems.

## Features

- **Physical Disk Management**:
  - List all available physical disks with detailed information
  - Mount any physical disk to a WSL distribution
  - Safely unmount disks when finished

- **USB Device Management**:
  - List all available USB devices
  - Bind and attach USB devices to WSL distributions
  - Detach and unbind devices when done

- **User-Friendly Interface**:
  - Interactive selection of WSL distributions
  - Detailed device information display
  - Clear success/error messages with colour coding

## Requirements

- Windows 10/11 with WSL2 installed
- Administrative privileges
- [usbipd-win](https://github.com/dorssel/usbipd-win/releases) installed (for USB device functionality)
- Modified WSL2 Microsoft kernel with `CONFIG_USB_STORAGE` enabled

## Installation

1. Clone this repository:
   ```
   git clone https://bitbucket.org/thtieig/mount-disk-into-wsl.git
   ```

2. Navigate to the directory:
   ```
   cd mount-disk-into-wsl
   ```

3. Ensure you have [usbipd-win](https://github.com/dorssel/usbipd-win/releases) installed for USB device support.

## Usage

1. Run the script as Administrator on your Windows 10/11 machine:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\wsl-device-manager.ps1
   ```

2. Follow the interactive prompts to:
   - Select device type (USB or physical disk)
   - Choose the WSL distribution
   - Select the specific device to mount/attach
   - Confirm when you want to unmount/detach the device

### mount-disk.sh

This Bash script is a simple wrapper designed to run `mount-disk.ps1` from WSL2 Linux in a new, elevated Windows PowerShell window. It ensures that the PowerShell script executes with Administrator privileges, which are required to mount physical disks into WSL. The script dynamically resolves the `.ps1` file path, so both files must reside in the same directory. Just run `./mount-disk.sh` from WSL2, and the PowerShell window will launch automatically.


## Example Workflow

### Attaching a USB Device:

1. Run the script as Administrator
2. Select option `[1]` for USB device
3. Choose your WSL distribution from the list
4. Select the USB device you want to attach
5. The script will bind and attach the USB device to your WSL distribution
6. When finished, press `Y` to detach the USB device

### Mounting a Physical Disk:

1. Run the script as Administrator
2. Select option `[2]` for Physical disk
3. Choose your WSL distribution from the list
4. Select the disk number you want to mount
5. The script will mount the disk to your WSL distribution
6. When finished, press `Y` to unmount the disk

## Troubleshooting

- **Administrator Rights**: Ensure you're running the script with administrator privileges.
- **usbipd Not Found**: Make sure you have installed [usbipd-win](https://github.com/dorssel/usbipd-win/releases).
- **WSL Distribution Not Found**: Verify that you have WSL installed and at least one distribution set up.
- **Device Mounting Fails**: Check if the device is already mounted or in use by another application.

## Contributing

Contributions are welcome! Feel free to submit issues or pull requests to help improve this tool.

## License

This project is licensed under the [MIT License](https://opensource.org/licenses/MIT).

## Acknowledgements

- Thanks to the developers of usbipd-win for providing USB/IP functionality for Windows
- Contributors: Claude, OpenAI, IONOS Llama 3.3... and Chris ;-)