#!/bin/bash
# Export the built UEFI FD for lisa.
# Run from the kernel checkout after building UEFI: devices/lisa/uefi/export.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../.."
FD_SRC="build/mu-silicium/Build/LisaPkg/RELEASE_CLANGPDB/FV/SILICIUM_UEFI.fd"
SHIM_SRC="build/mu-silicium/Build/LisaPkg/RELEASE_CLANGPDB/FV/BootShim.bin"
DTB_SRC="build/mu-silicium/Resources/DTBs/lisa.dtb"
UEFI_DIR="$here/uefi/files"
mkdir -p "$UEFI_DIR"
if [ -f "$FD_SRC" ]; then
	cp "$FD_SRC" "$UEFI_DIR/SILICIUM_UEFI.fd"
	echo "uefi/export.sh: copied $FD_SRC -> $UEFI_DIR/SILICIUM_UEFI.fd"
else
	echo "uefi/export.sh: $FD_SRC not found; build UEFI first (python3 Platforms/Xiaomi/LisaPkg/DeviceBuild.py in build/mu-silicium)"
	exit 1
fi
if [ -f "$SHIM_SRC" ]; then
	cp "$SHIM_SRC" "$UEFI_DIR/BootShim.bin"
	echo "uefi/export.sh: copied $SHIM_SRC -> $UEFI_DIR/BootShim.bin"
else
	echo "uefi/export.sh: $SHIM_SRC not found"
	exit 1
fi
if [ -f "$DTB_SRC" ]; then
	cp "$DTB_SRC" "$UEFI_DIR/device-tree.dtb"
	echo "uefi/export.sh: copied $DTB_SRC -> $UEFI_DIR/device-tree.dtb"
else
	echo "uefi/export.sh: $DTB_SRC not found; check Resources/DTBs/"
	exit 1
fi
echo "uefi/export.sh: UEFI files ready in $UEFI_DIR"