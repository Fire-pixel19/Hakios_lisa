#!/bin/bash
# Extract the UEFI device tree from lisa's vendor_boot partition.
# Run from this repo with phone in Android (adb root).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)

VENDOR_BOOT_IMG="$HERE/vendor_boot.img"
UEFI_DTB="$HERE/uefi/files/device-tree.dtb"

echo "pull-uefi-dtb.sh: Pulling vendor_boot from phone..."
adb pull /dev/block/by-name/vendor_boot "$VENDOR_BOOT_IMG" >/dev/null 2>&1 || {
    echo "pull-uefi-dtb.sh: Failed to pull vendor_boot partition"
    exit 1
}

# Check if it's a header_version 3 boot image (has vendor_boot magic)
# For header_version 3, the DTB is in the vendor_boot image
# Use mkbootimg.py to extract
echo "pull-uefi-dtb.sh: Extracting DTB from vendor_boot.img..."
python3 "$HERE/prebuilt/mkbootimg.py" --extract "$VENDOR_BOOT_IMG" --out "$HERE/vendor_boot_extracted" >/dev/null 2>&1 || {
    echo "pull-uefi-dtb.sh: Failed to extract vendor_boot.img"
    exit 1
}

# The DTB should be in vendor_boot_extracted/dtb
if [ -f "$HERE/vendor_boot_extracted/dtb" ]; then
    cp "$HERE/vendor_boot_extracted/dtb" "$UEFI_DTB"
    echo "pull-uefi-dtb.sh: Extracted DTB -> $UEFI_DTB"
else
    echo "pull-uefi-dtb.sh: No DTB found in vendor_boot_extracted/"
    # Try alternative: vendor_boot_extracted/*.dtb
    DTB_FILE=$(find "$HERE/vendor_boot_extracted" -name "*.dtb" -o -name "dtb" | head -1)
    if [ -n "$DTB_FILE" ]; then
        cp "$DTB_FILE" "$UEFI_DTB"
        echo "pull-uefi-dtb.sh: Extracted DTB from $DTB_FILE -> $UEFI_DTB"
    else
        echo "pull-uefi-dtb.sh: Could not find DTB in vendor_boot"
        exit 1
    fi
fi

# Cleanup
rm -rf "$HERE/vendor_boot_extracted" "$VENDOR_BOOT_IMG"

echo "pull-uefi-dtb.sh: Done. UEFI device tree ready at $UEFI_DTB"