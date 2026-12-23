# iPhone ↔ Mac A/V Sync Bridge (GitHub Pages Edition)

Zero local IP issues. Zero self-signed TLS certificate warnings. Real HTTPS WebRTC camera + microphone sync between iPhone and Mac from **anywhere** (same Wi-Fi or 4G/5G/remote networks).

## Live App
- **Dashboard:** `https://whitedevil3434.github.io/iphone-av-sync/`
- **iPhone Sender:** `https://whitedevil3434.github.io/iphone-av-sync/sender.html`
- **Mac Receiver:** `https://whitedevil3434.github.io/iphone-av-sync/receiver.html`

## Features
- **PeerJS (`1.5.5`, MIT) WebRTC signaling** + **vendored QR generator (`qrcode-generator 2.0.4`, MIT)** — zero external CDN dependency
- **Shared NTP/RTP A/V timestamps** + **48 kHz** audio lock
- **Call Mode (default, Echo Cancellation ON)** for WhatsApp & Messenger calls + **Studio Raw** toggle for headphones/music
- **Audio Sync Delay slider** (`0–1000 ms`, persisted + `?delay=`) + **1-tap Flash & 1 kHz Beep Sync Test**
- **OBS Browser Source flags:** `?clean=1`, `?autoaudio=1`, `?obs=1`, `?delay=ms`, `?sink=blackhole`
- **Audio Output routing** (`setSinkId`) with **Show Names** label unlock + safe reconnect cleanup
- **Wake Lock**, **Black-screen battery saver**, **Front/Back flip**, **720p/1080p 30/60fps**, **Auto-reconnect**
- **Built-in VDO.Ninja backup links** tuned with `&sync=0` / `&buffer=400&sync=0`

## WhatsApp Desktop & Messenger (Chrome) on macOS

### 1. One-time Mac setup (Virtual Camera + Virtual Mic)
Run the included helper script:
```bash
chmod +x setup-mac-cam-mic.sh
./setup-mac-cam-mic.sh
```
Check status only (no changes):
```bash
./setup-mac-cam-mic.sh --check
```
This checks/installs **BlackHole 2ch** (CoreAudio HAL virtual mic) from the Homebrew cask package, reloads `coreaudiod`, copies a clean **OBS Browser Source URL** to your clipboard, and opens **Audio MIDI Setup** + **OBS Studio**.

### 2. Lock 48 kHz & Approve Virtual Camera
1. **Audio MIDI Setup:** select **BlackHole 2ch** → set Format to **48,000 Hz** (prevents lip-sync drift).
2. **System Settings → General → Login Items & Extensions → Camera Extensions:** enable **OBS Virtual Camera**.
3. **System Settings → Privacy & Security → Camera & Microphone:** allow **OBS**, **WhatsApp**, and **Google Chrome**.

### 3. Option A — OBS All-in-One Bridge (Recommended)
1. In OBS → *Settings → Audio → Monitoring Device* → pick **BlackHole 2ch**.
2. Add a **Browser Source** with the OBS URL from the Dashboard (`receiver.html?room=YOUR_ROOM&clean=1&autoaudio=1&obs=1`):
   - Size: `1920 × 1080`
   - Check **Control audio via OBS**
3. In OBS Audio Mixer → *Advanced Audio Properties* → set the Browser Source's **Audio Monitoring** to **Monitor Only (mute output)**.
4. Click **Start Virtual Camera**.

> **Important:** Do not open Chrome Receiver and OBS Browser Source for the same room at the same time — PeerJS room receiver IDs are unique (`avsync-<room>-rx`).

### 4. Option B — Chrome Receiver Fallback
Open `receiver.html` in **Google Chrome** (Safari does not support `AudioContext.setSinkId`):
1. Click **Show Names** once so Chrome reveals `BlackHole 2ch`.
2. Select **BlackHole 2ch** in the dropdown.
3. Click **Enable Audio Output**.
4. Capture the Receiver window in OBS (click **Clean OBS Feed**) and click **Start Virtual Camera**.

### 5. WhatsApp Desktop & Messenger (Chrome) Settings
| App | Camera | Microphone | Speaker / Output |
|---|---|---|---|
| **WhatsApp Desktop** | `OBS Virtual Camera` | `BlackHole 2ch` | Mac Speakers / Headphones |
| **Messenger (Chrome)** | `OBS Virtual Camera` | `BlackHole 2ch` | Mac Speakers / Headphones |

- **Never** set macOS default **Output** to `BlackHole 2ch` — callers will hear their own echo.
- Keep **Audio: Call Mode** ON on the iPhone sender when using Mac speakers; use **Studio Raw** only with headphones.

## Troubleshooting
- **BlackHole 2ch not listed:** Run `./setup-mac-cam-mic.sh` and reboot your Mac once.
- **Duplicate Receiver error:** Close either the Chrome Receiver tab or the OBS Browser Source for that room.
- **Echo during calls:** Make sure iPhone sender is in **Call Mode** (green) and WhatsApp/Messenger Speaker is **not** set to `BlackHole 2ch`.
- **Lip-sync drift:** Lock **BlackHole 2ch** to **48,000 Hz** and fine-tune with **Sync Beep** + Audio Sync Delay slider.
