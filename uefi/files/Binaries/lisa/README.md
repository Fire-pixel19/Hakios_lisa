## Firmware Infos

- **Device:** Xiaomi 11 Lite 5G NE (lisa)
- **Region:** Global
- **Version:** `OS2.0.8.0.UKOMIXM` / HyperOS

## Patches/Fixes

### ButtonsDxe:

- **Reason:** To make the Power Button usable in UEFI.
- **Patch:** The Special Qcom Key Code (`0x102`) has been Changed to the Key Code Enter (`0xD`).
- **Patch Creator:** [Gustave Monce](https://github.com/gus33000)

### DALSYSDxe:

- **Reason:** To avoid Mismatched Cached Copies.
- **Patch:** Enabled Cache Coherence for UFS.
- **Patch Creator:** [Gustave Monce](https://github.com/gus33000)

### TzDxeLA:

- **Reason:** To make UEFI not Crash during UEFI Boot.
- **Patch:** The Global TZ Applet Variable has been Changed to `TRUE` from `FALSE`.
- **Patch Creator:** [N1kroks](https://github.com/N1kroks/)

### UsbConfigDxe:

- **Reason:** To make USB work in the OS.
- **Patch:** The USB Deinit Code has been Removed from Exit Boot Services Event to allow the OS to continue using the USB Port.
- **Patch Creator:** [Gustave Monce](https://github.com/gus33000)

### UsbMsdDxe:

- **Reason:** To make the Internal Storage be recognised as Hard Drives instead of USB Drives in Mass Storage.
- **Patch:** Changed Removable State to Non-Removable.
- **Patch Creator:** [N1kroks](https://github.com/N1kroks)

### ChargerExDxe:

- **Reason:** ChargerExDxe fails on lisa with `EFI_DEVICE_ERROR (0x8000000000000007)` when `battery=1`.
- **Workaround:** Keep `battery=0` in UEFI boot args; move battery reading to ADSP path in kernel.
- **Note:** This is a known issue with lisa's UEFI implementation.

## Extraction

Extract from your own phone's `vendor_boot` and UEFI firmware:

```bash
# From the phone (adb root):
adb pull /vendor/firmware/uefi/ Binaries/lisa/
# Or extract from vendor_boot.img using extract-dtb / mkbootimg tools
```

The following drivers are needed from the vendor firmware:
- ButtonsDxe
- DALSYSDxe
- TzDxeLA (or TzDxe)
- UsbConfigDxe
- UsbMsdDxe
- ChargerExDxe
- UsbDeviceDxe
- UsbfnDwc3Dxe
- UFSDxe
- QcomChargerDxe
- DisplayDxe (if USE_CUSTOM_DISPLAY_DRIVER=1)
- SPIDxe
- I2CDxe
- PmicDxe
- PmicGlinkDxe
- SPMIDxe
- TLMMDxe
- ClockDxe
- RPMhDxe
- NpaDxe
- PwrUtilsDxe
- CmdDbDxe
- VcsDxe
- ICBDxe
- HALIOMMUDxe
- SmemDxe
- HWIODxe
- ChipInfoDxe
- PlatformInfoDxe
- ProjectInfoDxe
- ULogDxe
- FeatureEnablerDxe
- DDRInfoDxe
- PILProxyDxe
- PILDxe
- IPCCDxe
- GLinkDxe
- CPRDxe (if USE_CUSTOM_DISPLAY_DRIVER=1)
- TsensDxe
- LimitsDxe
- GpiDxe
- UCDxe
- RNGDxe
- XhciDxe
- XhciPciEmulationDxe
- UsbPwrCtrlDxe
- UsbInitDxe
- EnvDxe
- ShmBridgeDxe
- ScmDxeLA
- SPMIDxe