# iPhone ↔ Mac A/V Sync Bridge (GitHub Pages Edition)

Zero local IP issues. Zero self-signed TLS certificate warnings. Real HTTPS WebRTC camera + microphone sync between iPhone and Mac from **anywhere** (same Wi-Fi or 4G/5G/remote networks).

## Live App
- **Dashboard:** `https://whitedevil3434.github.io/iphone-av-sync/`
- **How to use:**
  1. Open the Dashboard on your Mac.
  2. Scan the QR code with your iPhone Camera app (Safari).
  3. Tap **Start Camera + Mic** on your iPhone.
  4. Click **Open Mac Receiver** → **Enable Audio Output**.

## Features
- **PeerJS (`1.5.5`, MIT) WebRTC signaling** + **vendored QR generator (`qrcode-generator 2.0.4`, MIT)** — zero external CDN dependency
- **Shared NTP/RTP A/V timestamps** + **48 kHz** audio lock
- **Audio Sync Delay slider** (`0–1000 ms`) + **1-tap Flash & 1 kHz Beep Sync Test**
- **Wake Lock**, **Black-screen battery saver**, **Studio Raw mic toggle**, **Front/Back flip**, **720p/1080p 30/60fps**, **Auto-reconnect**, **Clean OBS Feed**
- **Audio Output routing** (`setSinkId`) — route directly into **BlackHole 2ch** in Chrome
- **Built-in VDO.Ninja backup links** tuned with `&sync=0` / `&buffer=400&sync=0`

## System-Wide Virtual Camera + Mic on macOS
```bash
brew install --cask obs blackhole-2ch
```
Reboot once after installing BlackHole 2ch, lock its sample rate to **48000 Hz** in Audio MIDI Setup, capture the Receiver (or VDO.Ninja View URL) in OBS Studio, and click **Start Virtual Camera**.
