#!/bin/bash
# Build LisaPkg UEFI for Xiaomi 11 Lite 5G NE (lisa).
# Clones Mu-Silicium, adds LisaPkg platform package, builds it.
# Run from the kernel checkout: devices/lisa/uefi/apply.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../.."
MU_DIR="build/mu-silicium"
if [ ! -d "$MU_DIR" ]; then
	git clone -q --depth 1 --branch release/202402 https://github.com/Microsoft/Mu-Silicium "$MU_DIR"
fi
cd "$MU_DIR"
# Copy LisaPkg platform package
cp -r "$here/files/Platforms/Xiaomi/LisaPkg" Platforms/Xiaomi/
# NOTE: Mu-Silicium needs HakiOS patches:
# 1. Boot shim copies payload to reserved address (0xF0000000, 64MB)
# 2. Boot manager starts loader.efi from payload instead of showing menu
# These patches are in hakios-uefi repo (not present here). For now, build without them.
# To apply patches manually:
#   git apply /path/to/hakios-uefi/patches/0001-boot-shim-copy-payload.patch
#   git apply /path/to/hakios-uefi/patches/0002-boot-manager-start-loader.patch
# Then re-run this script.
echo "uefi/apply.sh: LisaPkg ready at $MU_DIR/Platforms/Xiaomi/LisaPkg"
echo "uefi/apply.sh: To build, run: python3 Platforms/Xiaomi/LisaPkg/DeviceBuild.py"
echo "uefi/apply.sh: Output: $MU_DIR/Build/LisaPkg/RELEASE_CLANGPDB/FV/SILICIUM_UEFI.fd"