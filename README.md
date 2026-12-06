# Extroot

A guarded USB extroot setup utility packaged as an architecture-independent APK for OpenWrt 25.12+.

## Package

- Package: `exroot`
- Version: `1.1.0-r1`
- Build target: OpenWrt 25.12.6, `ath79/generic`
- Installed command: `/usr/sbin/exroot`

Installing the APK only installs the command and its declared dependencies. It does **not** partition, format, or modify any drive.

## Usage

Run as root:

```sh
exroot
```

The default target is `/dev/sda`. An alternate whole-disk device can be supplied, for example `exroot /dev/sdb`. The command accepts only whole-disk names of the form `/dev/sdX`.

Before making changes, it checks that the target exists, is not mounted or active swap, and is not currently backing `/overlay`. It then displays a destructive-operation warning and requires the exact confirmation `ERASE`.

**DANGER:** After confirmation, the selected disk's partition table is replaced with GPT and its first partition is formatted as ext4. All existing data on that disk is destroyed. Verify the selected device before confirming.

## Build and validation

GitHub Actions builds the APK with the OpenWrt 25.12.6 SDK for `ath79/generic`. The workflow also performs a shell syntax check. The APK is built and inspected as an artifact; it is not installed on a router as part of testing.

## Source and license

The extroot procedure is derived from the original project by [AmirHossein Choghaei](https://github.com/amirhosseinchoghaei/Increase-openwrt-disk-space). The original GPL-3.0 license is retained. The current script adds validation, explicit confirmation, error handling, and safer sequencing.
