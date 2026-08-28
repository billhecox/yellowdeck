// Copy this file into your TFT_eSPI library's "User_Setups" folder,
// then uncomment the matching include line in "User_Setup_Select.h".
//
// Target: ESP32-2432S028R "Cheap Yellow Display" (CYD), ST7789 panel variant
// Display: 2.8" 240x320 ST7789 over SPI
// Touch: XPT2046
//
// Use this instead of TFT_eSPI_Setup_CYD.h if your board renders the UI
// rotated into landscape with unused space on one side. Newer CYD boards
// ship an ST7789 controller rather than the original ILI9341; driving an
// ST7789 with ILI9341_DRIVER produces exactly that symptom.
//
// Quick check: an ILI9341 answers command 0xD3 with 0x00 0x00 0x93 0x41.
// The ST7789 boards return zeros / repeated bytes (display MISO is not
// readable on these panels), so the ID read is not a reliable positive test.

#define USER_SETUP_INFO "ESP32-2432S028R Cheap Yellow Display (ST7789)"

#define ST7789_DRIVER
#define TFT_WIDTH  240
#define TFT_HEIGHT 320

// The TFT_eSPI ST7789 init sequence issues INVON unconditionally
// (TFT_Drivers/ST7789_Init.h). This panel does not want it: without the
// override the background renders white and white text renders black.
#define TFT_INVERSION_OFF

// With CGRAM_OFFSET undefined, TFT_eSPI defaults this driver to TFT_MAD_RGB,
// which swaps red and blue on this panel (red draws blue, yellow draws cyan).
// 0 selects TFT_MAD_BGR. Note: 1 selects RGB and is a no-op here.
#define TFT_RGB_ORDER 0

#define TFT_MISO 12
#define TFT_MOSI 13
#define TFT_SCLK 14
#define TFT_CS   15
#define TFT_DC   2
#define TFT_RST  -1      // Reset is pulled high on many boards; -1 lets the driver ignore it
#define TFT_BL   21      // Backlight PWM pin
#define TFT_BACKLIGHT_ON HIGH

#define TOUCH_CS 33      // XPT2046 chip select

#define LOAD_GLCD
#define LOAD_FONT2
#define LOAD_FONT4
#define LOAD_FONT6
#define LOAD_FONT7
#define LOAD_FONT8
#define LOAD_GFXFF
#define SMOOTH_FONT

#define SPI_FREQUENCY  27000000     // Lowered from 40 MHz: fixes black/garbled screen on some CYD boards
#define SPI_READ_FREQUENCY 20000000
#define SPI_TOUCH_FREQUENCY 2500000
