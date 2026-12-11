#!/bin/bash
# Extract this phone's vendor firmware into the device repository's ignored local directory.
# Adapted for lisa (Xiaomi 11 Lite 5G NE) from redwood's pull-firmware.sh.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
FW="$HERE/firmware/lisa"

pull() {
	local category=$1; shift
	local dest="$FW/$category"
	mkdir -p "$dest"
	for source in "$@"; do
		adb pull "$source" "$dest/" >/dev/null 2>&1 || echo "pull-firmware.sh: not available: $source"
	done
	echo "pull-firmware.sh: $category: $(find "$dest" -type f | wc -l | tr -d ' ') files"
}

adb get-state >/dev/null
# GPU firmware: a660_* files in /vendor/firmware/
pull gpu /vendor/firmware/a660_gmu.bin /vendor/firmware/a660_sqe.fw /vendor/firmware/a660_zap.mdt /vendor/firmware/a660_zap.b00 /vendor/firmware/a660_zap.b01 /vendor/firmware/a660_zap.b02
# Wi-Fi firmware: wpss.* in /vendor/firmware_mnt/image/ and qca6750 board data
pull wifi /vendor/firmware_mnt/image/wpss.mdt /vendor/firmware_mnt/image/wpss.b00 /vendor/firmware_mnt/image/wpss.b01 /vendor/firmware_mnt/image/wpss.b02 /vendor/firmware_mnt/image/wpss.b03 /vendor/firmware_mnt/image/wpss.b04 /vendor/firmware_mnt/image/wpss.b05 /vendor/firmware_mnt/image/wpss.b06 /vendor/firmware_mnt/image/wpss.b07 /vendor/firmware_mnt/image/qca6750/bd_m20gl.elf /vendor/firmware_mnt/image/qca6750/regdb.bin /vendor/firmware_mnt/image/kodiak/wpss.qdb
# Audio DSP firmware: adsp.* in /vendor/firmware_mnt/image/ and tfa98xx.cnt
pull audio /vendor/firmware_mnt/image/adsp.mdt /vendor/firmware_mnt/image/adsp.b00 /vendor/firmware_mnt/image/adsp.b01 $(for i in $(seq -w 2 36); do echo "/vendor/firmware_mnt/image/adsp.b$i"; done) /vendor/firmware/tfa98xx.cnt
# Haptic firmware: aw8624_* in /vendor/firmware/
pull haptic /vendor/firmware/aw8624_haptic.bin /vendor/firmware/aw8624_rtp.bin
# Touch firmware: goodix_gt9897t_* in /vendor/firmware/
pull touch /vendor/firmware/goodix_gt9897t_fw_k9d_csot.bin /vendor/firmware/goodix_gt9897t_cfg_k9d_csot.bin /vendor/firmware/goodix_gt9897t_cfg_k9d.bin /vendor/firmware/goodix_gt9897t_fw_k9d.bin
# Bluetooth firmware: msbtfw*/msnv* in /vendor/bt_firmware/image/
pull bluetooth /vendor/bt_firmware/image/msbtfw10.tlv /vendor/bt_firmware/image/msbtfw11.mbn /vendor/bt_firmware/image/msbtfw11.tlv /vendor/bt_firmware/image/msbtfw11.ver /vendor/bt_firmware/image/msnv10.bin /vendor/bt_firmware/image/msnv11.bin
# Modem firmware: modem.* in /vendor/firmware_mnt/image/
pull modem /vendor/firmware_mnt/image/modem.mdt $(for i in $(seq -w 0 28); do echo "/vendor/firmware_mnt/image/modem.b$i"; done)
# Camera firmware: not found in vendor (deferred)
# pull camera /vendor/firmware/s5k5e9_*.bin /vendor/firmware/s5kgw3_*.bin /vendor/firmware/s5k3t2_*.bin /vendor/firmware/imx355_*.bin

# Also extract UEFI device tree from vendor_boot partition
echo "pull-firmware.sh: extracting UEFI device tree from vendor_boot..."
"$HERE/pull-uefi-dtb.sh" || echo "pull-firmware.sh: UEFI DTB extraction failed (run manually later)"

echo "pull-firmware.sh: done; firmware is local under firmware/lisa/ and excluded from Git"