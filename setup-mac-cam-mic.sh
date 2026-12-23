#!/usr/bin/env bash
set -euo pipefail

CHECK_ONLY=0
ROOM=""
for arg in "$@"; do
  case "$arg" in
    --check) CHECK_ONLY=1 ;;
    *) ROOM="$arg" ;;
  esac
done

BASE_URL="https://whitedevil3434.github.io/iphone-av-sync"
if [[ -z "$ROOM" ]]; then
  ROOM="av$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')"
fi
ROOM="$(printf '%s' "$ROOM" | tr -cd 'a-zA-Z0-9_-' | cut -c1-48)"
OBS_URL="${BASE_URL}/receiver.html?room=${ROOM}&clean=1&autoaudio=1&obs=1"
SENDER_URL="${BASE_URL}/sender.html?room=${ROOM}"

BLACKHOLE_DRIVER="/Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver"
OBS_APP="/Applications/OBS.app"
OBS_EXT="/Applications/OBS.app/Contents/Library/SystemExtensions/com.obsproject.obs-studio.mac-camera-extension.systemextension"
OBS_CFG_DIR="${HOME}/Library/Application Support/obs-studio"

echo "=== iPhone -> Mac (WhatsApp / Messenger) Virtual Cam + Mic Setup ==="
echo ""

# 1. Status check
if [[ -d "$BLACKHOLE_DRIVER" ]]; then
  echo "[OK] BlackHole 2ch driver installed: $BLACKHOLE_DRIVER"
  NEED_BLACKHOLE=0
else
  echo "[MISSING] BlackHole 2ch driver NOT installed in /Library/Audio/Plug-Ins/HAL/"
  NEED_BLACKHOLE=1
fi

if [[ -d "$OBS_APP" ]]; then
  echo "[OK] OBS Studio installed: $OBS_APP"
  NEED_OBS=0
else
  echo "[MISSING] OBS Studio NOT installed"
  NEED_OBS=1
fi

if [[ -d "$OBS_EXT" ]]; then
  echo "[OK] OBS Virtual Camera system extension bundle present"
else
  echo "[WARN] OBS Camera Extension bundle not found inside OBS.app"
fi

if [[ -d "$OBS_CFG_DIR" ]]; then
  echo "[OK] OBS Studio has been launched before ($OBS_CFG_DIR)"
else
  echo "[ACTION] OBS Studio has NOT been launched yet (needed to register Virtual Camera extension)"
fi

if [[ -d "/Applications/WhatsApp.app" ]]; then
  echo "[OK] WhatsApp Desktop installed"
else
  echo "[INFO] WhatsApp Desktop not found in /Applications/"
fi

if [[ -d "/Applications/Messenger.app" ]]; then
  echo "[OK] Messenger Desktop installed"
else
  echo "[INFO] Messenger Desktop not installed — use Messenger in Google Chrome (messenger.com)"
fi

echo ""
if [[ "$CHECK_ONLY" -eq 1 ]]; then
  echo "(--check mode: no changes made)"
  echo "Run without --check to install BlackHole 2ch and open OBS + Audio MIDI Setup:"
  echo "  ./setup-mac-cam-mic.sh $ROOM"
  exit 0
fi

# 2. Install BlackHole 2ch virtual microphone driver
if [[ "$NEED_BLACKHOLE" -eq 1 ]]; then
  PKG_PATH="$(find /opt/homebrew/Caskroom/blackhole-2ch /usr/local/Caskroom/blackhole-2ch -name 'BlackHole2ch-*.pkg' 2>/dev/null | sort -V | tail -n 1 || true)"
  if [[ -n "$PKG_PATH" && -f "$PKG_PATH" ]]; then
    echo "Installing BlackHole 2ch from downloaded package (requires macOS password):"
    echo "  $PKG_PATH"
    sudo installer -pkg "$PKG_PATH" -target /
  else
    echo "Downloading and installing BlackHole 2ch via Homebrew (requires macOS password):"
    brew install --cask blackhole-2ch
  fi

  echo "Reloading CoreAudio so macOS detects BlackHole 2ch..."
  sudo killall coreaudiod || true
  sleep 2

  if [[ -d "$BLACKHOLE_DRIVER" ]]; then
    echo "[OK] BlackHole 2ch installed!"
  else
    echo "[WARN] Driver not visible yet — reboot your Mac once after finishing."
  fi
fi

# 3. Install OBS Studio if missing
if [[ "$NEED_OBS" -eq 1 ]]; then
  echo "Installing OBS Studio via Homebrew..."
  brew install --cask obs
fi

# 4. Copy OBS Browser Source URL to clipboard
if command -v pbcopy >/dev/null 2>&1; then
  printf '%s' "$OBS_URL" | pbcopy
  echo ""
  echo "[COPIED] OBS Browser Source URL copied to clipboard!"
fi

echo ""
echo "=== Room Links (Room: $ROOM) ==="
echo "  iPhone Sender (open on iPhone Safari): $SENDER_URL"
echo "  OBS Browser Source (paste in OBS):     $OBS_URL"
echo ""
echo "=== Opening macOS Setup Apps ==="
open -a "Audio MIDI Setup" || true
open -a "OBS" || true
echo ""
echo "=== Final 4 Clicks ==="
echo "1) Audio MIDI Setup -> select 'BlackHole 2ch' -> Format: 48,000 Hz"
echo "2) macOS System Settings -> General -> Login Items & Extensions -> Camera Extensions -> enable OBS Virtual Camera"
echo "   (Also check Privacy & Security -> Camera & Microphone for OBS, WhatsApp, and Chrome)"
echo "3) In OBS Studio:"
echo "   - Settings -> Audio -> Monitoring Device -> 'BlackHole 2ch'"
echo "   - Sources -> + -> Browser -> paste OBS URL above (1920x1080, check 'Control audio via OBS')"
echo "   - Audio Mixer -> gear icon on Browser source -> Advanced Audio Properties -> Audio Monitoring: 'Monitor Only (mute output)'"
echo "   - Click 'Start Virtual Camera'"
echo "4) In WhatsApp Desktop AND Messenger (Chrome):"
echo "   - Camera:     OBS Virtual Camera"
echo "   - Microphone: BlackHole 2ch"
echo "   - Speaker:    MacBook Speakers / Headphones  (NEVER BlackHole 2ch!)"
echo ""
echo "Tip: If BlackHole 2ch does not appear in Audio MIDI Setup or WhatsApp yet, reboot your Mac once."
