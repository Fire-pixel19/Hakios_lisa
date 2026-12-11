# Xiaomi 11 Lite 5G NE (lisa) — HakiOS Device Port

Device-support repository for running **HakiOS (XNU + iOS 16.5)** on the **Xiaomi 11 Lite 5G NE (`lisa`)**. Includes the `LisaPkg` UEFI port, firmware extraction scripts, board configs, and hardware bring-up documentation.

**Target device:** Xiaomi 11 Lite 5G NE (`lisa`, model `2109119DI`, HyperOS `OS2.0.8.0.UKOMIXM`)
**SoC:** Qualcomm SM7325 (Snapdragon 778G, `kodiak` / SC7280 family)
**Reference port:** POCO X5 Pro 5G / Redmi Note 12 Pro Speed (`redwood`, `hakios-sm7325`)
**Upstream:** `oosexgang/hakios-xnu-kernel` (common) + `oosexgang/hakios-sm7325` (redwood device repo)

## Status Summary

| Subsystem | Status | Notes |
|-----------|--------|-------|
| CPU / cpufreq | works | 8 cores up (`bootcpu=7`); `cpufreq-epss` 1804/2400 MHz verified (`146->435`), `ddr-rpmh` |
| Thermal | works | SM7325 TSENS reads `38.2°C` (`run-lisa-phase4.log`) |
| Display | works | 1080×2400 @0xE1000000; `MiniIOMobileFramebuffer` (`16484 us`) + `backlight=2` DCS command mode |
| GPU | works | Adreno 642L (`0x6030500`) all 21 steps passed, `0x600dc0de` writeback |
| Touch | works | Goodix GT9897T (`BERLIN 9897T 05.01.80.03`, `dummy=4`, `10800x24000`) probed + reports |
| Buttons | works | PMK8350 power-on (`0x1001300`) + PM7325 GPIO6 (`0x1018d00`) verified |
| Storage (UFS) | works | `UFSDxe` + `ufshc` native read-only: 6 LUNs (GPT verified both ways), 110 partitions, 0 errors |
| Audio (speakers) | partial | Dual NXP TFA9873 (`0x4201`, rev `0x0b73`) probed at I²C `0x34`/`0x35`; ADSP/playback pending |
| Battery | missing | UEFI `ChargerExDxe` fails (`0x8000000000000007`); ADSP path TODO |
| Haptics | missing | AW8624 — new driver needed (adapt AW8697) |
| Wi-Fi | missing | WCN6750 `wpss.mdt` passes `mdt.h`; TZ `PAS_INIT_IMAGE` (`0x42000201`) hangs |
| Bluetooth | missing | WCN6750; deferred (redwood is missing) |
| Cellular | missing | Modem boots, sees network; no registration (redwood partial) |
| Cameras | missing | 4 sensors (S5K5E9, S5KGW3, S5K3T2, IMX355); deferred |

## Hardware Differences from Redwood

| Area | Redwood | Lisa | Impact |
|------|---------|------|--------|
| Display | DSI Video mode | **DSI Command mode** | Driver changes needed (TE/frame trigger) |
| Touch | Goodix GT9916 / FT3680 (SPI) | **Goodix GT9897T (k9d)** | Probe fails: supply `ldoc7`, bus/pins/clocks differ |
| Speakers | AW882xx | **Dual TFA98xx** (I²C 0x34/0x35, IRQ 102/24) | **New driver required** |
| Haptics | AW8697 | **AW8624** | **New driver required** (adapt AW8697 structure) |
| Cameras | Redwood sensors | S5K5E9 / S5KGW3 / S5K3T2 / IMX355 | Deferred, new drivers |
| Boot image | header v1/v2 | **header v3**, uncompressed kernel | Packaging + mkbootimg changes |
| UEFI | redwoodPkg | **lisaPkg** (OS2.0.6.0.UKOEUXM DXEs) | ChargerExDxe fails with battery=1 |

## SoC Values (soc.args)

All 16 `soc_*` addresses match redwood 100% (verified against `dtb_13.dtb`):

```
soc_ipa_base=0x1e40000
soc_gsi_base=0x1e04000
soc_ipcc=0x408000
soc_aoss=0xc300000
soc_rsc=0x18220000
soc_apps_smmu=0x15000000
soc_cmd_db=0x80860000
soc_mpss_mem=0x8b800000
modem_ipa_fw_at=0x8b710000
soc_smem=0x80900000
soc_imem=0x14600000
soc_ipa_stream=0x480
soc_ipa_stream_uc=0x482
soc_pas_mpss=0x4
soc_pas_ipa=0xf
soc_ipa_fw=yupik_ipa_fws
```

## Build & Run

### Prerequisites
- Unlocked bootloader, stock `fastboot` images for `lisa` (OS2.0.8.0.UKOMIXM)
- `adb` access with root (for `/sys/firmware/fdt`)
- Upstream `hakios-xnu-kernel` checkout

### One-time Setup
```bash
git clone https://github.com/oosexgang/hakios-xnu-kernel && cd hakios-xnu-kernel
tools/hakios-device.py sync
```

### Pull Firmware & SoC Args (phone in Android, adb root)
```bash
# From this repository (hakios-device-lisa):
./pull-firmware.sh       # GPU, Wi-Fi, BT, audio (tfa98xx.cnt), haptic, camera, modem
./pull-soc.sh            # Generates soc.args from /sys/firmware/fdt
```

### Build & Boot (RAM-only, iOS 16.5, nothing flashed)
```powershell
# 1. Boot resident.img into xnuloader (device in fastboot):
fastboot boot hakios-xnu-kernel\resident.img

# 2. Stage iOS 16.5 system-z.apfs (~3 GB, ~100s) and run-payload.bin:
fastboot -s xnuloader oem ramdisk
fastboot -s xnuloader stage system-z.apfs
fastboot -s xnuloader stage hakios-xnu-kernel\run-payload.bin
fastboot -s xnuloader oem run
```

### Expected Phase 3 Result
- Loader banner on screen
- `kernel.ver=` printed
- `hakios-kernel: N drivers built in (...)` with SoC drivers only
- 8 CPUs, bootcpu=7
- launchd reached, clean exit, phone returns to Android

## Milestone Order (per LISA_ARCHITECTURE_AND_PLAN.md)

1. **Phase 0** — Safety net: backups, return-to-Android verified
2. **Phase 1** — Scaffold device repo (this repo)
3. **Phase 2** — UEFI + boot image (lisaPkg, header v3, uncompressed kernel)
4. **Phase 3** — Minimal kernel boot to launchd (SoC drivers only)
5. **Phase 4** — SoC drivers: CPUFREQ, THERMAL, SOCINFO
6. **Phase 5** — Input: Buttons → Touch (GT9897T bring-up)
7. **Phase 6** — Storage (UFS read-only)
8. **Phase 7** — GPU (Adreno 642L, Mesa → Metal)
9. **Phase 8** — Native display (command-mode path, backlight, screen on/off)
10. **Phase 9** — Audio (ADSP, TFA98xx driver, battery via ADSP)
11. **Phase 10** — Wi-Fi (WCN6750)
12. **Phase 11** — Haptics (AW8624 driver)
13. **Phase 12** — Modem, Bluetooth, Cameras (optional, open-ended)
14. **Phase 13** — Publish: `tools/hakios-device.py split lisa ../hakios-device-lisa`

## Key Files

| File | Purpose |
|------|---------|
| `device.conf` | Device metadata & status (source of truth for docs) |
| `configs/lisa_defconfig` | Kernel defconfig (includes common + sc7280 + lisa.config) |
| `configs/lisa.config` | Device-specific Kconfig fragment |
| `soc/soc.conf` | SoC repository descriptor (identical to redwood's) |
| `soc/configs/sc7280.config` | SoC Kconfig fragment (identical to redwood's) |
| `soc.args` | 16 SoC boot-args from device tree |
| `pull-firmware.sh` | Extracts vendor firmware from phone via adb |
| `pull-soc.sh` | Generates soc.args from /sys/firmware/fdt |
| `board.dts` | Board description (in kernel's arch/arm64/boot/dts/lisa/) |
| `soc.dtsi` | SoC address map (in kernel's arch/arm64/boot/dts/lisa/) |
| `uefi/` | lisaPkg-based UEFI port (apply.sh / export.sh) |
| `prebuilt/` | SILICIUM_UEFI.fd, BootShim.bin, device-tree.dtb, ramdisk, mkbootimg.py |

## Verification Commands

```bash
# In hakios-xnu-kernel:
tools/boards.py check              # Validate board.dts / soc.dtsi
tools/boards.py status lisa        # What's enabled, what's next
tools/hakios-device.py check lisa  # Device repo consistency
```

## References

- [LISA_ARCHITECTURE_AND_PLAN.md](../LISA_ARCHITECTURE_AND_PLAN.md) — Full architecture & phased plan
- [lisa-vs-redwood.md](../lisa-vs-redwood.md) — Hardware comparison from DTB, vendor.img, run6.log
- Upstream docs: `porting/index.md`, `porting/repositories.md`, `docs/index.md`
- Redwood device repo: `hakios-sm7325` (reference implementation)

## Building `resident.img` and APFS Images

This repository (`hakios-device-lisa`) is the **device-support repository** and must be paired with `hakios-xnu-kernel` to build a bootable system:

- **Provided here**:
  - **UEFI (`uefi/`, `prebuilt/mkbootimg.py`)**: Patches Mu-Silicium (`uefi/apply.sh`) to build `SILICIUM_UEFI.fd` for `resident.img`.
  - **Firmware & board config (`pull-firmware.ps1`, `pull-firmware.sh`, `configs/`, `docs/`, `device.conf`)**: Scripts to extract `lisa` vendor firmware from an Android device and board Kconfig/docs.
- **Required from `hakios-xnu-kernel`**:
  - **For `resident.img`**: `xnuloader` (`arch/arm64/boot/`), `arch/arm64/boot/dts/lisa/board.dts` (including `ipc_legacy=1` and Goodix `coordinates = <1080 2400>`), and kernel/driver sources (`drivers/board/goodix.c`, `kernel/patches/`).
  - **For `root.apfs` and `system-z.apfs`**: `userland/userland/build.sh`, `tools/apfs/mkapfs.py`, `darwin/tools/select-system.py`, `userland/userland/src/inject.c` (with `keybagd`/`driverkitd`/`watchdogd` bypasses), `GL=1` / `libhakios-air.dylib` (Mesa/Adreno), and an unpacked iOS 16.5 (20F66) IPSW.

## Maintainer

Yash — see `device.conf` for contact