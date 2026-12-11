#!/bin/bash
# Pakai: PLATFORM=android tools/liveview.sh  (jalankan dari root project)
# Versi Windows: hanya Android (adb), iOS tidak tersedia.
PLATFORM="${PLATFORM:-android}"
OUT=.builder/artifacts/live
mkdir -p "$OUT"
while true; do
  if [[ "$PLATFORM" != "ios" ]]; then
    adb exec-out screencap -p > "$OUT/android.tmp.png" 2>/dev/null \
      && [[ -s "$OUT/android.tmp.png" ]] && mv "$OUT/android.tmp.png" "$OUT/android.png"
  fi
  sleep 3
done
