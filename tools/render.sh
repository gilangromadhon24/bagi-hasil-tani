#!/bin/bash
# Pakai (parameter lewat variabel lingkungan):
#   MODE=png SRC=design/screens/login.html OUT=design/png/login.png W=390 H=844 tools/render.sh
#   MODE=pdf SRC=promo/flyer-a5.html OUT=promo/out/flyer-a5.pdf tools/render.sh
# Versi Windows (Git Bash): Chrome di Program Files, path diubah ke format Windows.
CHROME="/c/Program Files/Google/Chrome/Application/chrome.exe"
SRCDIR="$(cd "$(dirname "$SRC")" && pwd -W)"
IN="file:///$SRCDIR/$(basename "$SRC")"
mkdir -p "$(dirname "$OUT")"
OUTW="$(cd "$(dirname "$OUT")" && pwd -W)/$(basename "$OUT")"
if [[ "$MODE" == "png" ]]; then
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --virtual-time-budget=4000 --window-size="${W:-390},${H:-844}" --screenshot="$OUTW" "$IN"
else
  "$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --virtual-time-budget=4000 \
    --print-to-pdf="$OUTW" "$IN"
fi
