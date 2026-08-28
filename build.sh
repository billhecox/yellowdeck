#!/usr/bin/env bash
# Build/upload YellowDeck for either CYD panel variant without editing the
# TFT_eSPI library, so boards with different controllers can coexist.
#
#   ./build.sh st7789 /dev/ttyUSB0     # newer CYD boards (ST7789)
#   ./build.sh ili9341 /dev/ttyUSB0    # original CYD boards (ILI9341)
#   ./build.sh st7789                  # compile only, no upload
#
# Symptom guide: if the UI draws rotated into landscape with unused space on
# one side, you have the ST7789 variant. See TFT_eSPI_Setup_CYD_ST7789.h.
set -euo pipefail

VARIANT="${1:-st7789}"
PORT="${2:-}"
SKETCH="$(cd "$(dirname "$0")" && pwd)/yellowdeck"
FQBN="esp32:esp32:esp32"

CLI="$(command -v arduino-cli || true)"
[ -n "$CLI" ] || CLI="$(dirname "$0")/../cyd/arduino-cli"
[ -x "$CLI" ] || { echo "arduino-cli not found (install it or drop a binary at ../cyd/arduino-cli)" >&2; exit 1; }

CFG=""
[ -f "$(dirname "$CLI")/arduino-cli.yaml" ] && CFG="--config-file $(dirname "$CLI")/arduino-cli.yaml"

COMMON="-DTFT_WIDTH=240 -DTFT_HEIGHT=320 \
-DTFT_MISO=12 -DTFT_MOSI=13 -DTFT_SCLK=14 -DTFT_CS=15 -DTFT_DC=2 -DTFT_RST=-1 \
-DTFT_BL=21 -DTFT_BACKLIGHT_ON=HIGH -DTOUCH_CS=33 \
-DLOAD_GLCD -DLOAD_FONT2 -DLOAD_FONT4 -DLOAD_FONT6 -DLOAD_FONT7 -DLOAD_FONT8 \
-DLOAD_GFXFF -DSMOOTH_FONT \
-DSPI_FREQUENCY=27000000 -DSPI_READ_FREQUENCY=20000000 -DSPI_TOUCH_FREQUENCY=2500000"

case "$VARIANT" in
  # TFT_INVERSION_OFF: ST7789_Init.h sends INVON unconditionally; this panel
  # does not want it. TFT_RGB_ORDER=0 selects BGR; the TFT_eSPI default for
  # this driver is RGB, which swaps red and blue here.
  st7789)  FLAGS="-DUSER_SETUP_LOADED -DST7789_DRIVER -DTFT_INVERSION_OFF -DTFT_RGB_ORDER=0 $COMMON" ;;
  ili9341) FLAGS="-DUSER_SETUP_LOADED -DILI9341_DRIVER $COMMON" ;;
  *) echo "usage: $0 [st7789|ili9341] [port]" >&2; exit 1 ;;
esac

BUILD_DIR="$(dirname "$0")/.build-$VARIANT"
echo "==> compiling ($VARIANT)"
# shellcheck disable=SC2086
"$CLI" compile $CFG --fqbn "$FQBN" \
  --build-property "compiler.cpp.extra_flags=$FLAGS" \
  --build-path "$BUILD_DIR" "$SKETCH"

if [ -n "$PORT" ]; then
  echo "==> uploading to $PORT"
  # shellcheck disable=SC2086
  "$CLI" upload $CFG --fqbn "$FQBN" -p "$PORT" --input-dir "$BUILD_DIR" "$SKETCH"
fi
