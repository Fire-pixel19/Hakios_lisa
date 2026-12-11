/*
 * HakiOS TFA98xx Speaker Amplifier Driver
 * For Xiaomi 11 Lite 5G NE (lisa) - Dual NXP TFA98xx on I2C 0x34/0x35
 *
 * Based on Linux's tfa98xx driver and redwood's AW88261 driver structure.
 * This is a placeholder - full implementation needed per Phase 9 of the plan.
 *
 * Hardware (from lisa-vs-redwood.md):
 * - Two TFA98xx amplifiers at I2C addresses 0x34 and 0x35
 * - IRQs: 102 and 24
 * - tfa98xx.cnt container firmware extracted from vendor.img
 * - Left/right (or woofer/tweeter) role from vendor config
 */

#include <hakios/hakios.h>
#include <hakios/driver.h>
#include <hakios/i2c.h>
#include <hakios/gpio.h>
#include <hakios/irq.h>
#include <hakios/sound.h>

#define TFA98XX_I2C_ADDR_LEFT   0x34
#define TFA98XX_I2C_ADDR_RIGHT  0x35
#define TFA98XX_IRQ_LEFT        102
#define TFA98XX_IRQ_RIGHT       24

#define TFA98XX_CNT_FIRMWARE    "tfa98xx.cnt"

struct tfa98xx_amp {
	struct hakios_i2c_client *client;
	int irq;
	bool is_left;
	struct tfa98xx_container *cnt;
	bool enabled;
};

struct tfa98xx_softc {
	struct hakios_device dev;
	struct tfa98xx_amp amps[2];
	struct hakios_sound_dai dai;
};

static int tfa98xx_read_reg(struct tfa98xx_amp *amp, uint16_t reg, uint16_t *val)
{
	return hakios_i2c_read_word(amp->client, reg, val);
}

static int tfa98xx_write_reg(struct tfa98xx_amp *amp, uint16_t reg, uint16_t val)
{
	return hakios_i2c_write_word(amp->client, reg, val);
}

static int tfa98xx_load_container(struct tfa98xx_amp *amp)
{
	// Load tfa98xx.cnt firmware container
	// Parse and apply profiles, calibrations
	return 0;
}

static int tfa98xx_power_on(struct tfa98xx_amp *amp)
{
	// Power-up sequence per TFA98xx datasheet
	// 1. Enable supplies (via RPMh/PMIC)
	// 2. Reset GPIO sequence
	// 3. Wait for DSP ready
	// 4. Load container firmware
	// 5. Configure profile/volume
	return 0;
}

static int tfa98xx_power_off(struct tfa98xx_amp *amp)
{
	// Mute before power-down to avoid pops
	// Disable DSP, supplies
	return 0;
}

static int tfa98xx_irq_handler(void *arg)
{
	struct tfa98xx_amp *amp = arg;
	uint16_t status;
	tfa98xx_read_reg(amp, 0x00, &status); // Status register
	// Handle clip, over-temp, UVP, etc.
	return HAKIOS_IRQ_HANDLED;
}

static int tfa98xx_dai_startup(struct hakios_sound_dai *dai)
{
	struct tfa98xx_softc *sc = dai->private;
	return tfa98xx_power_on(&sc->amps[0]) || tfa98xx_power_on(&sc->amps[1]);
}

static void tfa98xx_dai_shutdown(struct hakios_sound_dai *dai)
{
	struct tfa98xx_softc *sc = dai->private;
	tfa98xx_power_off(&sc->amps[0]);
	tfa98xx_power_off(&sc->amps[1]);
}

static int tfa98xx_probe(struct hakios_device *dev)
{
	struct tfa98xx_softc *sc = hakios_device_get_softc(dev);
	// Parse board.dts speaker { } node for:
	// - I2C bus (sda/scl GPIOs)
	// - addresses (0x34, 0x35)
	// - interrupts (102, 24)
	// - sound-pins (TDM/I2S pins)
	// - sound-function
	// Allocate and initialize both amplifiers
	return 0;
}

static int tfa98xx_remove(struct hakios_device *dev)
{
	return 0;
}

static struct hakios_driver tfa98xx_driver = {
	.name = "hakios,tfa98xx",
	.probe = tfa98xx_probe,
	.remove = tfa98xx_remove,
	.of_match = "tfa98xx",
};

HAKIOS_DRIVER_REGISTER(tfa98xx_driver);