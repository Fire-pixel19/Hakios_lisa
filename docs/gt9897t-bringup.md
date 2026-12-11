# Goodix GT9897T (`k9d`) Bring-Up Notes for `lisa`

## Hardware Facts (`[OBSERVED]` from `lisa.dtb` -> `/tmp/lisa.dts`)
- **Controller node**: `qupv3_se13_spi: spi@a94000` -> `xiaomi_k9_touch@0` (`compatible = "xiaomi,k9-spi"`)
- **Bus**: SPI (`reg = <0x00>`, `spi-max-frequency = <0x5b8d80>` = 6 MHz)
- **SPI pins (`qupv3_se13_spi_active`)**: `gpio52`, `gpio53`, `gpio54`, `gpio55` (`function = "qup15"`, `drive-strength = 6`)
- **Reset GPIO**: `goodix,reset-gpio = <0x3c 0x69 0x00>` -> **GPIO 105**
- **IRQ GPIO**: `goodix,irq-gpio = <0x3c 0x51 0x2800>` -> **GPIO 81** (`interrupts = <0x51 0x2008>`, `irq-flags = 0x02`)
- **I/O supply (`iovdd-supply`)**: `pm8350c_l2` (`ldoc2`, 1.8 V, `1620000..1980000 uV`)
- **Analog supply (`avdd-supply`)**: `pm8350c_l7` (`ldoc7`, 3.0 V, `3000000..3478464 uV`)
- **Panel coordinates**: `1080 x 2400` (`0x438 x 0x960`)
- **Firmware**: `goodix_gt9897t_fw_k9d.bin` / `goodix_gt9897t_fw_k9d_csot.bin`

## Root Causes of Initial `goodix` Probe Failure
1. **False FocalTech detection**: `board.dts` inherited `vendor-pins = <68 96>` from `redwood`. On `lisa`, `gpio96=1 gpio68=0`, causing `touch_chip_detect()` to select `TOUCH_FOCALTECH` and never probe Goodix.
2. **Missing RPMh AVDD enable**: `drivers/board/goodix.c` only toggled `PIN_AVDD` (GPIO 107, `redwood`'s external LDO enable) and ignored `WIRED->analog_supply` (`ldoc7` via RPMh).

## Fix Applied
- Added `rpmh_supply_on()` / `rpmh_supply_off()` in `drivers/board/goodix.c` to power `WIRED->analog_supply` (`ldoc7` at 3.0 V) via RPMh when configured.
- Added `touch_goodix=1` boot-arg in `touch_chip_detect()` to bypass the `redwood` FocalTech strap check on Goodix-only boards like `lisa`.
- Added Berlin-A (`GT9897T`) auto-detection in `goodix_probe()`: `fw_version` at `0x1000c`, `ic_info` at `0x10068`, and 4 SPI dummy bytes (`spi_dummy = 4`).

## Verified Result (`run-lisa-phase5-gt9897t.log`)
- `goodix: chip "BERLIN", firmware "9897T" 05.01.80.03, sensor 255 (dummy=4)`
- `goodix: touch report at 0x10338, coordinates up to 10800 x 24000`
- `goodix: goodix answers on pins driven by hand (data in on gpio52)`
- `goodix: at the run's end: 3 reports in 10 looks`
