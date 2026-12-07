#!/bin/sh
# exroot - generic, manually-confirmed USB extroot setup for OpenWrt 25.12+
# Based on the generic extroot approach in attila-lendvai/openwrt-auto-extroot.
# GPL-3.0-or-later.

set -eu

fail() { echo "ERROR: $*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || fail "Run as root."
[ -r /proc/mounts ] && [ -r /proc/swaps ] || fail "Cannot inspect mounted filesystems."

# Install prerequisites in the same order as AmirHossein's original script,
# replacing opkg with APK and retaining the original pauses between installs.
command -v apk >/dev/null 2>&1 || fail "APK package manager is required."

echo "Updating package indexes..."
apk update || fail "apk update failed; check repository configuration and network access."
sleep 2

echo "Installing USB storage driver..."
apk add kmod-usb-storage || fail "Could not install kmod-usb-storage."
sleep 2

echo "Installing USB UAS driver..."
apk add kmod-usb-storage-uas || fail "Could not install kmod-usb-storage-uas."
sleep 2

echo "Installing USB utilities..."
apk add usbutils || fail "Could not install usbutils."
sleep 2

echo "Installing block-mount..."
apk add block-mount || fail "Could not install block-mount."
sleep 2

echo "Installing ext4 kernel driver..."
apk add kmod-fs-ext4 || fail "Could not install kmod-fs-ext4."
sleep 2

echo "Installing ext4 filesystem tools..."
apk add e2fsprogs || fail "Could not install e2fsprogs."
sleep 2

echo "Installing partitioning tools..."
apk add parted || fail "Could not install parted."
sleep 2

# Let the kernel bind the newly installed USB mass-storage driver.
if command -v modprobe >/dev/null 2>&1; then
    modprobe usb-storage || fail "Could not load usb-storage."
elif [ -x /sbin/kmodloader ]; then
    /sbin/kmodloader || fail "Could not load the OpenWrt kernel modules."
else
    fail "No kernel module loader is available."
fi
sleep 5

# Only select devices whose sysfs path identifies them as USB storage.
is_usb_disk() {
    _name=$1
    [ -b "/dev/$_name" ] || return 1
    [ -e "/sys/block/$_name/device" ] || return 1
    _path="$(readlink -f "/sys/block/$_name/device" 2>/dev/null || true)"
    case "$_path" in */usb* ) return 0 ;; esac
    return 1
}

if [ "$#" -gt 1 ]; then
    fail "Usage: exroot [USB_DISK]"
fi

if [ "$#" -eq 1 ]; then
    DISK=$1
    case "$DISK" in /dev/*) ;; *) fail "Use a whole-disk path such as /dev/sda." ;; esac
    BASE=${DISK#/dev/}
    is_usb_disk "$BASE" || fail "$DISK is not detected as a USB disk."
else
    FOUND=""
    COUNT=0
    for SYSDEV in /sys/block/sd* /sys/block/mmcblk* /sys/block/nvme*; do
        [ -e "$SYSDEV" ] || continue
        BASE=${SYSDEV##*/}
        if is_usb_disk "$BASE"; then
            FOUND="/dev/$BASE"
            COUNT=$((COUNT + 1))
        fi
    done
    if [ "$COUNT" -eq 0 ]; then
        echo "USB device tree:"
        for USBDEV in /sys/bus/usb/devices/*; do
            [ -e "$USBDEV" ] || continue
            echo "$USBDEV"
        done
        echo "Loaded storage modules:"
        lsmod 2>/dev/null | grep -E 'usb_storage|scsi_mod|sd_mod' || true
        dmesg 2>/dev/null | grep -Ei 'usb|scsi|storage|sd[a-z]' | tail -30 || true
    fi
    [ "$COUNT" -eq 1 ] || {
        [ "$COUNT" -eq 0 ] && fail "No USB disk detected. Connect one or specify its whole-disk path."
        fail "More than one USB disk detected. Specify the intended disk explicitly."
    }
    DISK=$FOUND
    BASE=${DISK#/dev/}
fi

# Derive the first partition name for common Linux block-device families.
if echo "$BASE" | grep -Eq '^(mmcblk[0-9]+|nvme[0-9]+n[0-9]+)$'; then
    PART="${DISK}p1"
else
    PART="${DISK}1"
fi

[ -b "$DISK" ] || fail "Block device $DISK does not exist."
[ -d /overlay ] || fail "/overlay is not available."
command -v parted >/dev/null 2>&1 || fail "parted is still missing after package installation."
command -v mkfs.ext4 >/dev/null 2>&1 || fail "mkfs.ext4 is still missing after package installation."
command -v block >/dev/null 2>&1 || fail "block-mount is still missing after package installation."
command -v blockdev >/dev/null 2>&1 || fail "blockdev is missing."
command -v uci >/dev/null 2>&1 || fail "uci is missing."
command -v tar >/dev/null 2>&1 || fail "tar is missing."

# Refuse disks with any mounted partition or active swap.
while read -r SOURCE MOUNTPOINT REST; do
    case "$SOURCE" in "$DISK"|"$DISK"[0-9]*|"$DISK"p[0-9]*) fail "$SOURCE is mounted at $MOUNTPOINT." ;; esac
done < /proc/mounts

while read -r SWAPDEV REST; do
    case "$SWAPDEV" in "$DISK"|"$DISK"[0-9]*|"$DISK"p[0-9]*) fail "$SWAPDEV is active swap." ;; esac
done < /proc/swaps

OVERLAY_SOURCE="$(awk '$2 == "/overlay" { print $1; exit }' /proc/mounts)"
[ -n "$OVERLAY_SOURCE" ] || fail "Cannot identify the current /overlay source."
case "$OVERLAY_SOURCE" in
    "$DISK"|"$DISK"[0-9]*|"$DISK"p[0-9]*) fail "$DISK currently backs /overlay; refusing to erase it." ;;
esac

[ -d /mnt ] || fail "/mnt directory is missing."
if awk '$2 == "/mnt" { found=1 } END { exit !found }' /proc/mounts; then
    fail "/mnt is already mounted."
fi

echo
echo "USB disk selected: $DISK"
echo "Current /overlay source: $OVERLAY_SOURCE"
echo "WARNING: ALL PARTITIONS AND DATA ON $DISK WILL BE DESTROYED."
printf 'Type exactly "ERASE %s" to continue: ' "$DISK"
read -r ANSWER </dev/tty || fail "Cannot read confirmation from terminal."
[ "$ANSWER" = "ERASE $DISK" ] || fail "Cancelled."

echo "Creating GPT and one ext4 partition on $DISK..."
parted -s "$DISK" mklabel gpt mkpart primary ext4 1MiB 100%
blockdev --rereadpt "$DISK" 2>/dev/null || true

i=0
while [ ! -b "$PART" ] && [ "$i" -lt 15 ]; do
    sleep 1
    i=$((i + 1))
done
[ -b "$PART" ] || fail "Partition $PART did not appear."

echo "Creating ext4 filesystem..."
mkfs.ext4 -F -L extroot "$PART"

UUID="$(block info "$PART" | sed -n 's/.*UUID="\([^"]*\)".*/\1/p')"
[ -n "$UUID" ] || fail "Could not read the new filesystem UUID."

echo "Copying the current overlay..."
mount "$PART" /mnt
tar -C /overlay -cf /mnt/.exroot-overlay.tar .
tar -C /mnt -xf /mnt/.exroot-overlay.tar
rm -f /mnt/.exroot-overlay.tar
sync
umount /mnt

echo "Configuring extroot..."
uci -q delete fstab.rwm || true
case "$OVERLAY_SOURCE" in
    /dev/*)
        uci set fstab.rwm='mount'
        uci set fstab.rwm.device="$OVERLAY_SOURCE"
        uci set fstab.rwm.target='/rwm'
        ;;
esac

uci -q delete fstab.extroot || true
uci set fstab.extroot='mount'
uci set fstab.extroot.uuid="$UUID"
uci set fstab.extroot.target='/overlay'
uci set fstab.extroot.fstype='ext4'
uci set fstab.extroot.enabled='1'
uci set fstab.@global[0].delay_root='15'
uci set fstab.@global[0].check_fs='0'
uci commit fstab

sync
echo "Extroot configuration completed. Rebooting in 5 seconds..."
sleep 5
reboot
