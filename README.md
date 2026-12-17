# AirCast

AirCast is a Windows desktop app for sending your screen to Apple TV and other compatible AirPlay receivers.

## Features

- Discover receivers on the local network
- Select multiple receivers
- Mirror or extend the Windows desktop
- Enter a receiver PIN or password through the app
- Configure the requested stream buffer
- Adjustable 720p or 1080p output
- Install and remove AirCast through Windows Settings
- Windows Start Menu and Desktop shortcuts

> [!WARNING]
> AirPlay display streaming, virtual-monitor drivers, and Windows administrator integration require testing on the target device. AirCast 0.9 is a Windows 10/11 x64 application.

## Download

Download the setup package from the [latest GitHub release](../../releases/latest):

**`AirCastSetup.exe`**

The setup wizard:

1. Prompts for an installation folder
2. Installs Python 3.12 only when no registered Python installation is found
3. Copies AirCast, its engine, and its virtual-monitor driver
4. Adds AirCast to Windows **Installed Apps**
5. Creates Start Menu and Desktop shortcuts

The setup is intended for **Windows 10/11 x64**.

## Installation

1. Download `AirCastSetup.exe`.
2. Run the setup and choose an installation folder.
3. If Windows shows a security warning, verify the downloaded file and publisher before continuing.
4. Launch AirCast from the Desktop or Start Menu.

Python is not removed when AirCast is uninstalled.

## Usage

1. Keep your PC and Apple TV on the same network.
2. Open AirCast.
3. Wait for receivers to appear.
4. Select one or more receivers.
5. Choose **Mirror** or **Extend**.
6. Select **Connect**.

If a receiver requests authentication, enter its displayed PIN or configured password. Canceling a receiver's prompt skips that receiver.

In **Extend** mode, AirCast creates a temporary virtual monitor and makes it the Windows primary display while casting. When casting stops, the app attempts to restore the original primary display and remove the virtual monitor.

If the app closes unexpectedly, open **Windows Settings > System > Display** to restore the physical primary display manually if necessary.

## Settings

Settings include:

- 720p or 1080p resolution
- 30 FPS output
- A 100 ms, 250 ms, or 500 ms requested buffer
- Diagnostic logging

A larger buffer can improve playback stability but is not total end-to-end latency.

## Permissions and drivers

The virtual-monitor component uses the Amyuni USBMMIDD signed driver. Windows may request administrator approval when the app installs or enables the virtual monitor.

AirCast may require local-network discovery permission on first use. It should not be run as multiple instances.

## Build from source

Requirements:

- Windows 10/11 x64
- Inno Setup 6
- Internet access

Build the setup package:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\BUILD_SETUP.ps1
```

The generated installer is:

```text
dist\AirCastSetup.exe
```

The build script verifies the official Python 3.12.10 installer with its SHA-256 hash and Authenticode signature before embedding it.

For the application build scripts, third-party components, and original executable packaging, keep the `engine` and `driver` folders alongside the source.

## Included components

AirCast uses the following third-party components:

- [Inno Setup](https://jrsoftware.org/isinfo.php) for the Windows installer
- [Python](https://www.python.org/) 3.12.10
- [Doubletake](https://github.com/omarroth/doubletake) 0.7.0
- [USBMMIDD virtual-monitor driver](https://www.amyuni.com/) 2.0
- PyInstaller and the Python runtime

Review each component's license and redistribution terms before distributing the installer.

The virtual-monitor and Doubletake license details are included in the `driver` and `engine` folders.

## Troubleshooting

### No receiver appears

- Confirm both devices are on the same network
- Check that local-network access is allowed
- Temporarily disable VPN software
- Restart the Apple TV or AirPlay receiver

### Stuttering or dropped frames

- Try a 250 ms or 500 ms buffer
- Lower the resolution
- Move closer to the Wi-Fi router or use Ethernet

### A monitor remains enabled after casting

Open **Windows Settings > System > Display** and remove or disable the unexpected virtual monitor, then reopen AirCast.

## Version

Current version: **0.9**
