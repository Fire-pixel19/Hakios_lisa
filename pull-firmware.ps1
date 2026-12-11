# Extract this phone's vendor firmware into the device repository's ignored local directory.
# Run with PowerShell: .\pull-firmware.ps1

$FW = "C:/Users/Yash/Documents/Final_HAKIOS/hakios-device-lisa/firmware/lisa"

function Pull-File($source, $destDir) {
    $fname = Split-Path $source -Leaf
    $tmp = "/data/local/tmp/$fname"
    adb shell "su -c 'cp $source $tmp && chmod 644 $tmp'" | Out-Null
    $destPath = "$FW/$destDir"
    if (-not (Test-Path $destPath)) { New-Item -ItemType Directory -Path $destPath | Out-Null }
    adb pull $tmp $destPath | Out-Null
    Write-Host "Pulled $fname to $destDir"
}

Write-Host "Extracting GPU firmware..."
$gpuFiles = @('a660_gmu.bin', 'a660_sqe.fw', 'a660_zap.mdt', 'a660_zap.b00', 'a660_zap.b01', 'a660_zap.b02')
foreach ($f in $gpuFiles) { Pull-File "/vendor/firmware/$f" "gpu" }

Write-Host "Extracting WiFi firmware..."
$wifiFiles = @('wpss.mdt', 'wpss.b00', 'wpss.b01', 'wpss.b02', 'wpss.b03', 'wpss.b04', 'wpss.b05', 'wpss.b06', 'wpss.b07')
foreach ($f in $wifiFiles) { Pull-File "/vendor/firmware_mnt/image/$f" "wifi" }
Pull-File "/vendor/firmware_mnt/image/qca6750/bd_m20gl.elf" "wifi"
Pull-File "/vendor/firmware_mnt/image/qca6750/regdb.bin" "wifi"
Pull-File "/vendor/firmware_mnt/image/kodiak/wpss.qdb" "wifi"

Write-Host "Extracting Audio DSP firmware..."
Pull-File "/vendor/firmware_mnt/image/adsp.mdt" "audio"
Pull-File "/vendor/firmware_mnt/image/adsp.b00" "audio"
Pull-File "/vendor/firmware_mnt/image/adsp.b01" "audio"
for ($i = 2; $i -le 36; $i++) {
    $f = "adsp.b" + $i.ToString("00")
    Pull-File "/vendor/firmware_mnt/image/$f" "audio"
}
Pull-File "/vendor/firmware/tfa98xx.cnt" "audio"

Write-Host "Extracting Haptic firmware..."
Pull-File "/vendor/firmware/aw8624_haptic.bin" "haptic"
Pull-File "/vendor/firmware/aw8624_rtp.bin" "haptic"

Write-Host "Extracting Touch firmware..."
$touchFiles = @('goodix_gt9897t_fw_k9d_csot.bin', 'goodix_gt9897t_cfg_k9d_csot.bin', 'goodix_gt9897t_cfg_k9d.bin', 'goodix_gt9897t_fw_k9d.bin')
foreach ($f in $touchFiles) { Pull-File "/vendor/firmware/$f" "touch" }

Write-Host "Extracting Bluetooth firmware..."
$btFiles = @('msbtfw10.tlv', 'msbtfw11.mbn', 'msbtfw11.tlv', 'msbtfw11.ver', 'msnv10.bin', 'msnv11.bin')
foreach ($f in $btFiles) { Pull-File "/vendor/bt_firmware/image/$f" "bluetooth" }

Write-Host "Extracting Modem firmware..."
Pull-File "/vendor/firmware_mnt/image/modem.mdt" "modem"
for ($i = 0; $i -le 28; $i++) {
    $f = "modem.b" + $i.ToString("00")
    if (adb shell "su -c 'test -f /vendor/firmware_mnt/image/$f'") {
        Pull-File "/vendor/firmware_mnt/image/$f" "modem"
    }
}

Write-Host "Firmware extraction complete!"