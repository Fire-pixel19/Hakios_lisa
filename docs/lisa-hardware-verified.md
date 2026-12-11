# Verified Hardware Facts for `lisa` (from `lisa.dtb` & Live Runs)

## 1. Storage (UFS) — `works` (`run-lisa-phase6-ufs.log`)
- **Controller**: `0x1d84000`, `CAP 1587031f` (32 slots, 64-bit), `VER 300`.
- **Verified**: `ufs=2 ufs_native=1` read-only across all 6 LUNs (LUN 0–5 GPT headers verified both ways), 110 partitions, 6 reads, 0 errors.

## 2. Display (Phase 8)
- **Framebuffer**: `1080 x 2400` at `0xE1000000` (UEFI GOP), `MiniIOMobileFramebuffer` flips 3 frames through pipe `0xae05000` (`ctl 0xae16000`).
- **Panel (`lisa.dtb`)**: command mode, `qcom,compression-mode = "dsc"`, `slice-height = 8`, `slice-width = 540` (`0x21c`), `slice-per-pkt = 1`, `8 bpc`, `8 bpp`, `block-prediction-enable`, DCS brightness (`0x51`).

## 3. Speakers — Dual NXP TFA98xx (Phase 9)
- **I²C Bus**: `qupv3_se3_i2c: i2c@98c000` (`gpio12` SDA, `gpio13` SCL).
- **Amp 1 (`tfa98xx_1@34`)**: I²C `0x34`, `reset-gpio = GPIO 2`, `irq-gpio = GPIO 102`, `spk-sw-gpio = GPIO 101`.
- **Amp 2 (`tfa98xx_2@35`)**: I²C `0x35`, `reset-gpio = GPIO 6`, `irq-gpio = GPIO 24`.

## 4. ADSP & Wi-Fi (Phase 9/10)
- **MDT Loader (`mdt.h`)**: Fixed `0x1000`-aligned ELF hash segment offset check; `adsp.mdt` (`36` segments at `0x86700000`) and `wpss.mdt` (`7` segments at `0x9ae00000`) both pass `mdt_header_whole()`.
- **Active Blocker**: `smc 0x42000201` (`SCM_PAS_INIT_IMAGE`) hangs inside TrustZone for `PAS_ADSP` (`0x1`) and `PAS_WPSS` (`0x6`), whereas `PAS_GPU` (`0xd`) succeeds.
