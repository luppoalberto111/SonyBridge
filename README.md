<div align="center">

# SonyBridge

**An unofficial, open-source macOS app for Sony headphones — Noise Cancelling, Ambient Sound, EQ, DSEE and battery, without the phone.**

---

</div>

## Why

Sony locks headphone settings behind their mobile-only *Sound Connect* app. If you live on a Mac,
you're stuck. SonyBridge talks to the headphones directly over Bluetooth RFCOMM using Sony's
reverse-engineered binary protocol — no phone required.

The original [SonyHeadphonesClient](https://github.com/Plutoberth/SonyHeadphonesClient) only spoke Sony's
**first-generation** protocol, so newer headsets (WH-CH720N, XM4/XM5, WF-series, LinkBuds…) just timed
out on connect. SonyBridge adds full **second-generation ("v2") protocol** support in a native SwiftUI app.

## 🪟 The status bar panel

Everything the app can do is in the panel that opens under the menu bar icon: the noise mode,
the ambient level, focus on voice, the equalizer, DSEE, the capability-gated settings and the
device details. The panel is a view over the same state as the window, so the two never disagree.

There are two apps, and both carry the panel:

| App | What it is |
|-----|------------|
| **SonyHeadphonesClient** | The window app: the panel *and* the window with the same sections. |
| **Panel** | The menu-bar app: the panel and nothing else. It connects to the headset on its own, so the window app does not have to be running. |

A headset has one Bluetooth link, so run one of them at a time — whichever is running owns the
connection, and the other shows the connection error.

| The panel | The window |
|-----------|------------|
| ![The status bar panel with the noise controls](docs/screenshots/status-panel-sound.png) | ![The window in dark mode](docs/screenshots/window-dark.png) |
| ![The status bar panel with the device details](docs/screenshots/status-panel.png) | ![The window in light mode](docs/screenshots/window-light.png) |

The panel is Liquid Glass on macOS 26 and later and the regular material before that. The window
follows the system appearance, the accent color and the accessibility settings, in light and dark.

## ✨ Features

- 🎚️ **Ambient Sound Control** — Noise Cancelling · Ambient Sound (0–20 levels) · Off
- 🗣️ **Focus on Voice** passthrough
- 🎛️ **Equalizer** — presets *and* a full **Manual mode** with 5 bands + Clear Bass
- ✨ **DSEE** — Sony's audio upscaling for compressed sources
- 🔋 **Battery level** — live percentage, including **per-earbud + case** for TWS models
- 🎧 **Codec & firmware** readout
- 🧩 **Capability-gated extras** — Auto Power-Off · Speak-to-Chat · Adaptive Volume (only shown when your device supports them)
- 🖼️ **Device hero image** — your headphones' official Sony product render
- 🔄 **Live button sync** — changes made on the headset reflect in the app
- 🔌 **Auto-connect** to your already-paired Sony headset
- 🧬 **Dual-protocol** — auto-detects and speaks either protocol generation
- 📊 **Battery in the menu bar** — the status item shows the level next to its symbol
- 🧩 **Menu bar only mode** — no Dock icon, no window, until you ask for them
- 🖥️ **Native macOS UI** — system materials, semantic colors, and the controls macOS itself ships with

## 🎧 Supported headphones

| Status | Devices |
|--------|---------|
| ✅ **Verified** | WH-CH720N, Sony ULT WEAR (WH-ULT900N) |
| 🟢 **Expected** (v2, over-ear — NC/Ambient/battery/EQ) | WH-1000XM5, WH-1000XM6, WH-XB910N, WH-CH520 |
| 🟡 **v2 earbuds** (controls work; battery format differs) | WF-1000XM4, WF-1000XM5, WF-C700N, LinkBuds S |
| 🔵 **Legacy** (v1 protocol — NC/Ambient only) | WH-1000XM4, WH-1000XM3, WH-1000XM2, WH-XB900N, MDR-XB950BT |

> Only the WH-CH720N is fully hardware-verified. Others share the same protocol family, so the basics
> should work — per-model quirks are untested. Reports and PRs for other devices are very welcome.

## 🔬 How it works

Sony headphones expose a vendor RFCOMM/SPP service. Commands are framed as:

```
<START 0x3e> ESCAPE( <TYPE> <SEQ> <4-byte BE length> <PAYLOAD> <checksum> ) <END 0x3c>
```

Two protocol generations exist, distinguished by their SDP service UUID:

- **v1** — `96CC203E-…` — WH-1000XM3 and older
- **v2** — `956C7B26-…` — WH-CH720N, Sony ULT WEAR, XM4/XM5, WF-series, LinkBuds…

SonyBridge tries v1 first, falls back to v2, and remembers which succeeded. The v2 path adds the mandatory
init handshake and per-frame host-ACK the newer devices require, plus battery, EQ and DSEE inquiry commands.
Protocol byte layouts were cross-referenced against
[**GadgetBridge**](https://codeberg.org/Freeyourgadget/Gadgetbridge)'s Sony implementation.

## 🛠️ Development

```bash
# Build and run the window app (window + panel)
xcodebuild -project SonyHeadphonesClient.xcodeproj -scheme SonyHeadphonesClient build

# Build and run the menu-bar app (panel only)
xcodebuild -project SonyHeadphonesClient.xcodeproj -scheme Panel build

# The unit tests and the snapshot tests
xcodebuild test -project SonyHeadphonesClient.xcodeproj -scheme SonyHeadphonesClient \
  -destination 'platform=macOS'
```

The snapshot tests compare the interface against the reference images in
`SonyHeadphonesClientSnapshotTests/__Snapshots__`. To re-record them after a change to the UI,
run the script — it signs the test host without entitlements for the run, because the sandboxed
app cannot write the reference images into the repository:

```bash
./scripts/record-snapshots.sh
```

The protocol layer has its own tests, which run without Xcode:

```bash
cd SonyBTKit && swift run CoreProtocolTests
```

### Layout

| Path | What lives there |
|------|------------------|
| `Features/Panel/` | The status item, the panel and the sections it shows |
| `PanelApp/` | The menu-bar app's entry point (the panel target) |
| `UI/DesignSystem/` | The colors, surfaces and controls the whole app is built from |
| `Views/` | The window's screens |
| `Models/` | The domain state the interface renders |
| `SonyBTKit/` | The protocol, the Bluetooth transport and the Swift client |

The design of the panel is written down in
[`docs/plans/status-bar-panel.md`](docs/plans/status-bar-panel.md).

## ⚠️ Disclaimer

This project is **not affiliated with, endorsed by, or connected to Sony**. It talks to your headphones
using a reverse-engineered protocol, for interoperability. Use at your own risk.

## 📄 License

[MIT](LICENSE).
