# Extroot

A generic, architecture-independent USB extroot utility for OpenWrt 25.12+.

## Run the standalone script (no APK installation)

On the router, run as root:

```sh
wget -qO- "https://raw.githubusercontent.com/mfranjbar/Extroot/main/exroot.sh?v=a50fb072" | sh
```

This streams the script directly to the shell without saving it as a file or installing the exroot APK. The script first updates APK indexes and installs the required USB/extroot packages, then detects the USB disk. The repository must be public for unauthenticated raw access.

## Package

- Package: `exroot`
- Version: `1.2.0-r1`
- Package architecture: `all`
- Installed command: `/usr/sbin/exroot`
- Not tied to a specific router, device profile, or CPU architecture

Installing the APK only installs the command and its dependencies. It does not modify any disk.

## Usage

Run as root:

```sh
exroot
```

If exactly one USB disk is detected, it is selected automatically. If multiple USB disks are connected, specify the intended whole disk:

```sh
exroot /dev/sda
```

The utility checks that the selected device is detected through USB sysfs, is not mounted, is not active swap, and is not backing the current `/overlay`. It supports common `/dev/sdX`, `/dev/mmcblk…`, and `/dev/nvme…` partition naming conventions when the device is actually connected through USB.

Before formatting, it displays the selected disk and requires the exact confirmation `ERASE /dev/DEVICE`.

**DANGER:** After confirmation, the selected disk's partition table is replaced with GPT and its first partition is formatted as ext4. Every existing partition and all data on that disk are destroyed. Never run this on a disk containing data you need.

## Design

The implementation follows the generic extroot approach used by [attila-lendvai/openwrt-auto-extroot](https://github.com/attila-lendvai/openwrt-auto-extroot), but deliberately does not run automatically during boot and does not format a drive without an explicit interactive confirmation. Router-specific LED mappings, device profiles, and fixed `/dev/sda` assumptions are not used.

## Build and validation

GitHub Actions builds the architecture-independent APK against multiple OpenWrt 25.12.6 SDK targets (ath79, ramips, mediatek, and x86) and runs shell syntax checks. The workflow does not install the package on a physical router.

## License

GPL-3.0-or-later.
