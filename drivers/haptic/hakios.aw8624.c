/*
 * HakiOS AW8624 Haptic Driver
 * For Xiaomi 11 Lite 5G NE (lisa) - Awinic AW8624
 *
 * Based on redwood's AW8697 driver structure (drivers/haptic/hakios.aw8697.c).
 * AW8624 and AW8697 are both Awinic RAM/RTP haptic drivers with different register maps.
 * This is a placeholder - full implementation needed per Phase 11 of the plan.
 *
 * Hardware (from lisa-vs-redwood.md):
 * - AW8624 haptic motor
 * - aw8624_haptic.bin & aw8624_rtp.bin extracted from vendor.img
 * - I2C bus, reset, interrupt GPIOs need verification from DTB
 * - f0-calibration needs measurement
 */

#include <hakios/hakios.h>
#include <hakios/driver.h>
#include <hakios/i2c.h>
#include <hakios/gpio.h>
#include <hakios/irq.h>
#include <hakios/haptic.h>

#define AW8624_I2C_ADDR         0x5A  // VERIFY from DTB
#define AW8624_RAM_SIZE         1024
#define AW8624_RTP_SIZE         256

// AW8624 Register Map (different from AW8697)
#define AW8624_REG_ID           0x00
#define AW8624_REG_SYSCTL       0x01
#define AW8624_REG_PLAYCFG      0x02
#define AW8624_REG_RTPCTL       0x03
#define AW8624_REG_WAVSEQ1      0x04
#define AW8624_REG_WAVSEQ2      0x05
#define AW8624_REG_WAVSEQ3      0x06
#define AW8624_REG_WAVSEQ4      0x07
#define AW8624_REG_WAVSEQ5      0x08
#define AW8624_REG_WAVSEQ6      0x09
#define AW8624_REG_WAVSEQ7      0x0A
#define AW8624_REG_WAVSEQ8      0x0B
#define AW8624_REG_GAIN         0x0C
#define AW8624_REG_F0_CALI      0x0D
#define AW8624_REG_VBAT         0x0E
#define AW8624_REG_LRA_RES      0x0F
// ... more registers per AW8624 datasheet

struct aw8624_softc {
	struct hakios_device dev;
	struct hakios_i2c_client *client;
	int irq;
	int reset_gpio;
	uint8_t f0_calibration;
	bool enabled;
	struct hakios_haptic_device haptic;
};

static int aw8624_read_reg(struct aw8624_softc *sc, uint8_t reg, uint8_t *val)
{
	return hakios_i2c_read_byte(sc->client, reg, val);
}

static int aw8624_write_reg(struct aw8624_softc *sc, uint8_t reg, uint8_t val)
{
	return hakios_i2c_write_byte(sc->client, reg, val);
}

static int aw8624_reset(struct aw8624_softc *sc)
{
	// Hardware reset sequence
	hakios_gpio_set(sc->reset_gpio, 0);
	hakios_delay_ms(2);
	hakios_gpio_set(sc->reset_gpio, 1);
	hakios_delay_ms(5);
	return 0;
}

static int aw8624_load_firmware(struct aw8624_softc *sc)
{
	// Load aw8624_haptic.bin (RAM) and aw8624_rtp.bin (RTP)
	// Parse and write to device registers
	return 0;
}

static int aw8624_calibrate_f0(struct aw8624_softc *sc)
{
	// F0 calibration per AW8624 datasheet
	// Measure resonant frequency, write to REG_F0_CALI
	sc->f0_calibration = 0x0D; // Placeholder from redwood's AW8697
	aw8624_write_reg(sc, AW8624_REG_F0_CALI, sc->f0_calibration);
	return 0;
}

static int aw8624_play_effect(struct hakios_haptic_device *hdev, int effect_id, int strength)
{
	struct aw8624_softc *sc = hdev->private;
	// Map effect_id to waveform sequence (RAM or RTP)
	// Configure play configuration, gain, trigger
	return 0;
}

static int aw8624_stop(struct hakios_haptic_device *hdev)
{
	struct aw8624_softc *sc = hdev->private;
	// Stop playback, put in standby
	return 0;
}

static int aw8624_irq_handler(void *arg)
{
	struct aw8624_softc *sc = arg;
	uint8_t status;
	aw8624_read_reg(sc, AW8624_REG_SYSCTL, &status);
	// Handle interrupts (over-temp, etc.)
	return HAKIOS_IRQ_HANDLED;
}

static int aw8624_probe(struct hakios_device *dev)
{
	struct aw8624_softc *sc = hakios_device_get_softc(dev);
	// Parse board.dts haptic { } node for:
	// - I2C bus (sda/scl GPIOs)
	// - reset GPIO
	// - interrupt GPIO
	// - f0-calibration
	// Initialize device, load firmware, calibrate F0
	return 0;
}

static int aw8624_remove(struct hakios_device *dev)
{
	struct aw8624_softc *sc = hakios_device_get_softc(dev);
	// Safe-off: ensure motor stops on panic/remove
	aw8624_stop(&sc->haptic);
	return 0;
}

static struct hakios_haptic_ops aw8624_haptic_ops = {
	.play_effect = aw8624_play_effect,
	.stop = aw8624_stop,
};

static struct hakios_driver aw8624_driver = {
	.name = "hakios,aw8624",
	.probe = aw8624_probe,
	.remove = aw8624_remove,
	.of_match = "aw8624",
};

HAKIOS_DRIVER_REGISTER(aw8624_driver);