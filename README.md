# Extroot

Convert the original USB extroot setup script into an installable APK package for OpenWrt 25.12+.

## Package

The package installs the `exroot` command and declares the required USB, ext4, block-mount, and partitioning packages as dependencies.

Installing the APK does **not** repartition or format the USB drive. Run the command manually only when you intend to configure extroot:

```sh
exroot
```

## Important warning

Running `exroot` repartitions `/dev/sda` using GPT and formats `/dev/sda1` as ext4. **All existing partitions and data on /dev/sda will be destroyed.** Do not run it on a USB drive currently used as extroot.

## Install

Download the APK from the [latest GitHub Release](https://github.com/mfranjbar/Extroot/releases/latest), then install:

```sh
apk add --allow-untrusted ./exroot_1.0.0-r1.apk
```

The package is architecture-independent; runtime dependencies are resolved from the router's configured OpenWrt repositories.

## Build target

GitHub Actions builds for OpenWrt 25.12.6, target `ath79/generic`.

## Original script

Based on the original project by [AmirHossein Choghaei](https://github.com/amirhosseinchoghaei/Increase-openwrt-disk-space).
