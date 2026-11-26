# SonyBridge — Status Bar Panel & Native macOS UI Plan

**Status:** phases 0-7 done
**Scope:** the macOS menu bar (status item) becomes the primary surface, built as a native
macOS panel in the Vorssaint design language. The app collapses from two processes into one.

---

## 1. Current state (audit)

| Area | Today | Problem |
|---|---|---|
| Menu bar | `MenuBarKit` is a **separate `LSUIElement` app** with an `NSMenu` | Its `MenuBarFeature` has **no Bluetooth client**. `connectTapped`, `ambientModeTapped`, `ambientLevelPicked`, `focusOnVoicePicked` emit delegate actions that **nobody handles** — Connect and Ambient do nothing. |
| Processes | `SonyHeadphonesClient` (window) + `MenuBarKit` (status item) | Two processes, one RFCOMM link. Only one can hold the socket to the headset. Today the menu bar app never connects, so the split buys nothing and blocks a real panel. |
| Top bar of window | `DeviceHeroView` has a floating `…` + `power` circle pair | Not a toolbar; scrolls away with the content; no title, no connection state, no unified spacing. |
| Design system | 6 hard-coded asset colorsets (`bg`, `card`, `cardHi`, `highlight`, `foreground*`) | Dark-first, fixed values. **No light-mode parity**, no semantic macOS colors, no elevations, no type scale. |
| Controls | Hand-rolled `ModeButton` circles, `PlainButtonStyle` chips, `MenuPickerStyle` | Reads as a custom app, not a Mac app. |
| Window | `.windowStyle(.hiddenTitleBar)`, 380×560, scrollable column of cards | No title bar, no unified header, no native sections/sidebar. |

**Reference:** `vorssaint/vorssaint-utils` — `Sources/Vorssaint/UI/Theme.swift`
(`PanelSurface`, `panelCard()`, `panelGlassSurface()`, `sectionTitle()`) and
`Sources/Vorssaint/UI/MenuPanel/MenuPanelView.swift` (icon tab bar, glass panel,
`OverlayScrollView`, footer buttons, height capped to the screen's visible frame).

---

## 2. Decisions taken

1. **"Top bar" = the macOS status item.** The status item panel is the primary UI.
2. **One process.** The menu bar code moves into the main app. The main app owns the
   Bluetooth client, the status item and the window. `MenuBarKit.app` is retired.
3. **Native first.** Native AppKit chrome (NSStatusItem + NSPanel), native SwiftUI controls,
   system semantic colors, light **and** dark appearance, Reduce Motion / Reduce Transparency
   respected, Liquid Glass on macOS 26+ with a material fallback for macOS 14–15.

---

## 3. Target architecture

```
SonyHeadphonesClient.app            (single process, single bundle id)
├── AppFeature                      (TCA root)
│   ├── session: HeadphonesSessionFeature   ← OWNER of HeadphonesClient + HeadphonesUIState
│   │     • connect / disconnect / polling / every device command
│   │     • @Shared(.headphonesState) so panel and window read one copy
│   ├── panel: StatusPanelFeature    ← selected tab, panel visibility
│   └── launchAtLogin: LaunchAtLoginFeature
├── StatusItemController             (NSStatusItem, icon, click → toggle panel)
├── PanelWindowController            (NSPanel: .nonactivatingPanel, .floating, no title bar)
├── StatusPanelView (SwiftUI)        ← the whole UI described below
└── MainWindowView (SwiftUI)         ← same design system, wide layout (deep dive)
```

**Key structural changes**

- `MenuBarFeature` → `StatusPanelFeature`; `StatusMenuController` → `StatusItemController` +
  `PanelWindowController` (NSPanel, not NSPopover: it never steals key focus, survives the
  window closing, and can host a `NSVisualEffectView` / Liquid Glass background cleanly).
- `ConnectedReducer` / `DisconnectedReducer` keep their view-facing logic, but the **effects**
  (client calls, polling) move up into `HeadphonesSessionFeature` so the panel and the window
  drive the same code path. No duplicated command logic.
- `MenuBarKit` app target + `MenuBarKitTests` target are removed from the Xcode project;
  `MenuBarKitTests` becomes `StatusPanelFeatureTests` inside the main test target.
- `LSUIElement` stays off (we want a Dock icon and a window), but a new preference
  *"Menu bar only"* switches `NSApp.setActivationPolicy(.accessory)` at runtime so the app can
  live purely in the status bar, Vorssaint-style.

---

## 4. The panel

### 4.1 Anatomy

```
┌────────────────────────────────────────────┐  ← NSPanel, 332pt wide, glass background
│  ╭──────────────────────────────────────╮  │
│  │ ◉  WH-1000XM5              ⟳   ⏻    │  │  ← header: thumbnail, name, refresh, power
│  │    ● 80%  ·  LDAC  ·  v2            │  │  ← status line: battery, codec, protocol
│  ╰──────────────────────────────────────╯  │
│                                            │
│  ╭──────────────────────────────────────╮  │
│  │  ( ◉ )  ( ◐ )  ( ≡ )  ( ⚙ )  ( ⓘ )  │  │  ← icon tab bar (Vorssaint pattern)
│  ╰──────────────────────────────────────╯  │
│                                            │
│  ┌──────────────────────────────────────┐  │
│  │ NOISE CONTROL                        │  │
│  │  ╭────────────╮╭──────────╮╭──────╮ │  │  ← section title + segmented control
│  │  │ Noise     ││ Ambient  ││ Off  │ │  │
│  │  ╰────────────╯╰──────────╯╰──────╯ │  │
│  │                                      │  │
│  │  Ambient level              12      │  │
│  │  ────────────●────────────────       │  │
│  │                                      │  │
│  │  Focus on Voice              [ ●──]  │  │
│  └──────────────────────────────────────┘  │
│                                            │
│  ╭──────────────╮              ╭────────╮  │
│  │ ⚙ Settings   │              │ ⏻ Quit │  │  ← footer (Vorssaint pattern)
│  ╰──────────────╯              ╰────────╯  │
└────────────────────────────────────────────┘
```

### 4.2 Tabs (icon bar) — every feature of the app is here

| Tab | Symbol | Contents |
|---|---|---|
| **Sound** | `ear` / `waveform` | Noise Cancelling · Ambient Sound · Off (segmented), ambient level 1–max with readout, Focus on Voice toggle |
| **Equalizer** | `slider.vertical.3` | Preset chips (Off, Bright, Excited, Mellow, Relaxed, Vocal, Treble, Bass, Speech, Manual) + Manual mode: 5 band sliders (or 10 on the WH-1000XM6 layout) + Clear Bass |
| **Audio** | `sparkles` | DSEE toggle, codec / firmware readout |
| **Settings** | `gearshape` | Speak to Chat, Adaptive Volume, Auto Power Off picker, Launch at Login |
| **Device** | `info.circle` | Status, battery (single / L+R / +case, charging), codec, firmware, protocol version, Bluetooth MAC — replaces today's `…` popover |

Disconnected state replaces the tab content with a **Connect** button and the list of paired
Sony devices (same flow as today's `DisconnectedView`), plus the error/hint line.

### 4.3 Behavior

- Click the status item → panel opens below the icon; click again or outside → closes.
  `Esc` closes. The panel never becomes key (`.nonactivatingPanel`), so typing in another app
  is not interrupted.
- Panel height is capped to the screen's `visibleFrame` minus the menu bar + arrow, so it
  never flips to the side of the icon (Vorssaint hit this and documents the fix).
- **Live sync:** the existing 2 s dynamic poll and 1.5 s connection watchdog keep running
  while connected, so headset-side button presses show up in the panel immediately.
- **Loading:** each control keeps a mini `ProgressView` while its write is in flight and is
  disabled until the device acknowledges — current behavior preserved.
- **Errors:** an inline banner at the top of the content area, dismissible, red accent.
- Capability gating is preserved: EQ / DSEE / Auto Power Off / Speak to Chat / Adaptive
  Volume rows only appear when the device answered the probe.

### 4.4 Native macOS feel — material and color

| | macOS 26+ (Liquid Glass) | macOS 14–15 |
|---|---|---|
| Panel background | `.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 22))` over the wallpaper | `NSVisualEffectView` / `.regularMaterial` |
| Cards | Translucent card fill + hairline border + rim highlight | Same, with `.regularMaterial` base |
| Accent | `Color.accentColor` | `Color.accentColor` |

Guarded with `#if compiler(>=6.2)` + `#available(macOS 26.0, *)` so older Xcode in CI still
compiles (same trick as Vorssaint). `Reduce Transparency` → opaque surfaces;
`Increase Contrast` → stronger borders; `Reduce Motion` → no spring/scale animations.

### 4.5 Design system (new, shared by panel and window)

New folder `UI/DesignSystem/`:

- `Tokens.swift` — spacing, corner radii, stroke widths, control heights.
- `Surfaces.swift` — `PanelSurface` (base fill, card fill, control fill, border, rim highlight,
  raised fill/shadow), `panelCard()`, `panelGlassSurface()`, `sectionTitle()` — ported from
  Vorssaint's `Theme.swift` and adapted.
- `Controls.swift` — `SegmentedModeControl` (3-up pill), `ChipGrid` (EQ presets),
  `StatRow`, `StatusBadge`, `LevelSlider`, `ToggleRow`, `PanelButton`, `IconTabBar`.
- `Typography.swift` — 10/11/12/13/15 pt scale, semibold labels, monospaced numerals for
  values (like macOS System Settings).
- **Semantic colors replace the asset catalog.** `bg`/`card`/`cardHi`/`foreground*`/`highlight`
  become `NSColor.controlBackgroundColor`, `labelColor`, `secondaryLabelColor`,
  `separatorColor`, `Color.accentColor`. The Theme colorsets are dropped (or kept only as the
  brand accent). Consequence: correct light mode, correct vibrancy, correct contrast — for free.

---

## 5. The main window

Same design system, wide layout, so the app is not two different products:

- A native **title bar** (`toolbar` style) with the app name, the device name as a subtitle,
  and Connect / Disconnect / Refresh actions.
- The same section cards as the panel, laid out in a wider column (e.g. 520 pt), so the panel
  is the quick surface and the window is the deep dive (Music.app / System Settings model).
- The existing `ConnectedView` / `DisconnectedView` / `AmbientView` / `EqualizerView` /
  `DseeView` / `SettingsView` are refactored into these shared card components instead of
  being rewritten from scratch.
- Optional: the window can be closed entirely and reopened from the panel footer
  ("Open Main Window") or by clicking the Dock icon.

---

## 6. Implementation phases

Each phase ends green: `xcodebuild build` + `xcodebuild test` (unit + snapshot) + SwiftLint.

**Phase 0 — Baseline.** Run the existing build/test suite, record current snapshot images,
note the CI Xcode version. No code changes.

**Phase 1 — Design system.** Add `UI/DesignSystem/` (tokens, surfaces, controls, typography).
Switch the existing views onto it. Replace the asset colors with semantic colors; add light
mode. Snapshot baselines re-recorded here (expected churn — intentional).

**Phase 2 — Single process.** Move `MenuBarKit/*` into the main app target; delete the
`MenuBarKit` app target and its test target from the Xcode project; add
`StatusItemController` (NSStatusItem) and `PanelWindowController` (NSPanel). Add the
"Menu bar only" preference and the runtime activation-policy switch. The status item shows
the headphones glyph; clicking it opens an empty shell panel.

**Phase 3 — State unification.** Introduce `HeadphonesSessionFeature` as the single owner of
`HeadphonesClient` + `HeadphonesUIState`; move the command effects out of `ConnectedReducer`
into it; re-parent `ConnectedReducer` / `DisconnectedReducer` / `MenuBarFeature` as views over
the shared session state. Wire the previously dead menu bar delegate actions.

**Phase 4 — Panel content.** Build the panel for real: header, icon tab bar, the five
sections, footer, disconnected state, error banner, loading states, height capping.

**Phase 5 — Window alignment.** Native toolbar + shared section cards in the window; keep the
existing per-feature reducers and their unit tests intact.

**Phase 6 — Polish and accessibility.** Keyboard shortcuts (⌘K connect / ⇧⌘D disconnect),
`Esc` to close, focus rings, VoiceOver labels on the icon tabs, `.help()` tooltips,
`contentTransition` on numeric changes, Reduce Motion / Reduce Transparency paths,
`accessibilityDisplayShouldIncreaseContrast` borders.

**Phase 7 — Tests, docs, CI.** Unit tests for `StatusPanelFeature` and the session feature;
snapshot tests for every panel section and both window states; README/screenshots; CI
keeps building on `macos-latest` (the `#if compiler(>=6.2)` guard covers older Xcode).

---

## 7. Files touched

**New**
```
UI/DesignSystem/{Tokens,Surfaces,Controls,Typography}.swift
Features/Session/HeadphonesSessionFeature.swift
Features/Panel/{StatusPanelFeature,StatusPanelView,StatusItemController,PanelWindowController}.swift
Features/Panel/Sections/{SoundSection,EqualizerSection,AudioSection,SettingsSection,DeviceSection}.swift
```

**Moved / renamed**
```
MenuBarKit/MenuBarFeature.swift      → Features/Panel/StatusPanelFeature.swift
MenuBarKit/MenuBarKitAppDelegate.swift→ Features/Panel/StatusItemController.swift
MenuBarKit/MenuBarApp.swift          → (deleted, merged into the main app)
```

**Modified**
```
SonyHeadphonesClient.xcodeproj/project.pbxproj   (remove MenuBarKit targets, add new files)
Views/{Connected,Disconnected,Ambient,Equalizer,Dsee,Settings,DeviceHero,About}View.swift
AppFeature.swift / MainScreenFeature.swift / SonyHeadphonesClientApp.swift / AppDelegate.swift
info.plist (LSUIElement off, optional accessory mode at runtime)
Localizable.xcstrings (new strings for the panel)
```

**Deleted**
```
Assets.xcassets/Theme/*.colorset   (replaced by semantic colors)
```

---

## 8. Risks

| Risk | Mitigation |
|---|---|
| Hand-editing `project.pbxproj` breaks the build | Change the project in small steps; build after each; commit the pbxproj separately from code |
| Snapshot test churn (every view restyles) | Re-record in Phase 1 as one deliberate commit; keep the same test names so history stays readable |
| `glassEffect` needs Xcode 26+ SDK | `#if compiler(>=6.2)` guard + `.regularMaterial` fallback; CI on `macos-latest` is unaffected |
| Refactoring `ConnectedReducer` breaks many unit tests | The reducer's public actions stay; only effects move. Tests updated in the same commit, no behavior change |
| Two processes today: retiring `MenuBarKit` changes the login item | `LaunchAtLoginFeature` already uses `SMAppService.mainApp` → points at the single app. Add a migration note in the README |
| Panel steals focus / fights the menu bar | `.nonactivatingPanel`, `.floating` level, `.statusBar`-adjacent positioning, `Esc` handling, and no `NSApp.activate` on open |

---

## 9. What the first four phases turned out to be

The plan is the map; the work changed a few details along the way.

- **The panel is an `NSPopover`, not an `NSPanel`.** A popover closes on an outside click,
  anchors itself to the status item and, on macOS 26, is Liquid Glass on its own. The app
  only has to host a SwiftUI view in it and let AppKit do the rest.
- **No `HeadphonesSessionFeature` was needed.** The panel is a view over the *existing*
  store: `StatusPanelView` takes `StoreOf<AppFeature>` and scopes into
  `mainScreen.connected.ambient`, `…equalizer`, `…dsee` and `…settings`. The window and the
  panel therefore share the connection, the polling and the shared `HeadphonesUIState`
  without moving a single effect out of `ConnectedReducer`.
- **The noise mode is a popup button in the panel.** `NSSegmentedControl` needs about 380pt
  for "Noise Canceling | Ambient Sound | Off"; the panel is 360pt wide. The window keeps the
  segmented control, the panel uses `Picker(.menu)` - the same localization, no new strings.
- **The cards are translucent on the panel.** `cardSurface()` reads a `cardStyle` from the
  environment: an opaque system card in the window, a translucent card on the glass panel.
- **The panel follows its content.** The hosting controller uses `sizingOptions`, so the
  panel is as tall as the section it shows.
- **Re-recording snapshots** needs the app to be unsandboxed, because the test host cannot
  write into the repository:
  `xcodebuild test … CODE_SIGN_ENTITLEMENTS=""` (with the references deleted first).

## 9b. The panel as its own app

The panel is also a standalone target, `Panel` (`PanelApp/`), for people who never want the
window. It is an `LSUIElement` app: no Dock icon, no window, the status item and the panel are
the whole interface. It compiles the same domain layer and panel views as the window app, so the
two cannot drift apart, and it connects to the headset on its own.

The panel knows it is running in the panel app through the `isPanelOnly` environment value, and
in that mode it leaves out the two things that belong to a window: the *Open Window* footer
button and the *Menu Bar Only* switch.

## 10. What is left

Phase 7 is done: the README shows the panel and the window, and points at the
development commands; the release workflow builds the app from the current
layout.

Two things would come next, both optional:

- **The window could be the deep dive.** It shows the same sections as the
  panel, but its layout is the old column of cards rather than the panel's
  sections side by side.
- **The status item could show more.** It carries the battery level; a second
  line with the codec or the connection state would be the next step.

## 11. Definition of done

- Clicking the status item opens a native, translucent panel that contains **every** feature
  of the app: connect, noise control, ambient level, focus on voice, equalizer (presets +
  manual + clear bass), DSEE, speak to chat, adaptive volume, auto power off, launch at login,
  device details, disconnect.
- The panel looks and behaves like a Mac app: system material, semantic colors, correct in
  light and dark, correct under Reduce Motion / Reduce Transparency / Increase Contrast.
- One process owns the headset; the status item and the window agree at all times.
- The main window matches the panel's design language and keeps working.
- Unit tests, snapshot tests and SwiftLint all pass; CI green.
