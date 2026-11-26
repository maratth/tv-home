#!/usr/bin/env bash
# Replace the launcher's wallpapers with your own photos (JPEG, PNG or WebP; 1920x1080 landscape is
# ideal, bigger photos are shrunk on the TV). They show up the next time the home screen opens.
# The photos already sent are replaced, not added to.
# Usage: tools/push-wallpapers.sh <folder>     Back to the built-in photos: tools/push-wallpapers.sh --reset
set -euo pipefail
cd "$(dirname "$0")/.."
SRC="${1:?usage: tools/push-wallpapers.sh <folder> | --reset}"
DIR=/sdcard/Android/data/com.mihir.tvhome/files/wallpapers
PY="${PY:-tools/venv/bin/python}"
export MSYS_NO_PATHCONV=1 # Git Bash on Windows would rewrite the /sdcard paths

# adb where it works (Windows, Linux), the Python client where macOS blocks it.
if command -v adb >/dev/null && adb get-state >/dev/null 2>&1; then
  shell() { adb shell "$1"; }
  push() { adb push -q "$1" "$2"; }
else
  shell() { "$PY" -I tools/tv.py "$1"; }
  push() { "$PY" -I tools/tv.py --push-b64 "$1" "$2"; }
fi

shell "rm -rf $DIR"
if [ "$SRC" = "--reset" ]; then
  echo "Back to the built-in photos."
  exit 0
fi
shell "mkdir -p $DIR"
n=0
for f in "$SRC"/*; do
  case "$(printf '%s' "$f" | tr '[:upper:]' '[:lower:]')" in
    *.jpg|*.jpeg|*.png|*.webp) push "$f" "$DIR/$(basename "$f")"; n=$((n + 1)) ;;
  esac
done
[ "$n" -gt 0 ] || { echo "No JPEG, PNG or WebP photo in $SRC; the built-in photos stay."; exit 1; }
echo "$n photos sent. Press Home on the remote to see them."
