<div align="center">

<img src="docs/icon.png" alt="DisplayControl App Icon" width="96" height="96" />

# DisplayControl

**A lightweight, zero-dependency macOS 26+ menu bar controller for display scaling, Flexible HiDPI, DDC/CI brightness, 1D LUT color calibration, and system colors.**

[![macOS 26+](https://img.shields.io/badge/macOS-26.0%2B-0A84FF?style=flat-square&logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-arm64-1C1C1E?style=flat-square&logo=apple&logoColor=white)](#requirements)
[![Pure Swift](https://img.shields.io/badge/Swift-Pure%20Swift%20%C2%B7%200%20Deps-F05138?style=flat-square&logo=swift&logoColor=white)](#architecture)
[![Lines of Code](https://img.shields.io/badge/Code-~3.7k%20LOC-30D158?style=flat-square)](#architecture)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

[Features](#features) · [Screenshots](#screenshots) · [Install](#build--install) · [CLI](#cli-usage) · [Architecture](#architecture) · [Safety](#safety--shortcuts)

<br />

<img src="docs/screenshots/hero.png" alt="DisplayControl Liquid Glass UI Showcase — Display Mode, Main Popover, and Image Adjustments" width="100%" />

</div>

---

## Why DisplayControl?

- **Built for macOS 26+ Liquid Glass** — Native `AppKit` + `SwiftUI` menu bar popover with real `NSSlider` Liquid Glass thumbs, critically damped spring transitions, and zero-jitter layout.
- **Zero Dependencies, Instant Build** — Just 4 Swift files (~3,700 LOC), no Xcode project bloat, no SPM/CocoaPods dependencies. Compiles and signs in seconds with a single `swiftc` invocation.
- **0% GPU Color Calibration** — Hardware 1D LUT tables (`CGSetDisplayTransferByTable`) for contrast, gamma, gain, color temperature, quantization, and per-channel RGB, plus optional screenshot-excluded compositor filters.
- **Scriptable CLI Included** — Switch resolutions, toggle HiDPI favorites, adjust brightness, or apply LUT presets directly from Terminal, Shortcuts, or Raycast.

---

## Features

### Display Scaling & Flexible HiDPI
- **Instant Mode Switching** — Switch logical resolutions, refresh rates, and HiDPI/LoDPI modes via CoreGraphics (`CGConfigureDisplayWithDisplayMode`) from either the quick Resolution slider or the **Display Mode** subpanel.
- **Favorite Modes** — Pin frequently used resolutions per display UUID with one-click `[★ Manage…]` and aspect-ratio filtering.
- **1-Click Flexible HiDPI Override** — Generates display override plists (`/Library/Displays/Contents/Resources/Overrides/DisplayVendorID-<vid>/DisplayProductID-<pid>`) to unlock 16px-step 2× Retina HiDPI scaling on external 1440p and 4K monitors.
- **Accurate Link Bit-Depth Detection** — Reads physical display link depth (`8-bit` / `10-bit`) from `IOMobileFramebufferShim` (`ColorElements`), avoiding false 10-bit compositor framebuffer reports on 8-bit monitors.

### Combined Brightness & Hardware DDC/CI
- **Built-in Displays** — Controls native backlight via `DisplayServices` without ever capping macOS brightness keys (`F1`/`F2`), Control Center, True Tone, or XDR headroom.
- **External Monitors (Apple Silicon)** — Hardware DDC/CI brightness (`VCP 0x10`) and sharpness (`VCP 0x87`) over `IOAVServiceWriteI2C`, seamlessly blended with software LUT dimming for ultra-low night brightness.

### 17 Real-Time Image Adjustments
- **Hardware 1D Color Table (`🎨` · 0% GPU)** — Contrast, Gamma, Gain, Highlight, Shadow, Color Temperature, Quantization, plus independent Red / Green / Blue Gamma and Gain sliders.
- **Compositor Filter Layer (`CABackdropLayer` + `CAFilter`)** — Saturation, Vibrance, Hue, and Sepia. Automatically excluded from screenshots and screen recordings (`window.sharingType = .none`).
- **Quick Controls** — Toggle **Enable Color Table Control**, **Suspend All Adjustments**, or **Reset All Adjustments** per display.

### Text Clarity & System Colors
- **Text Clarity** — Switch macOS Font Smoothing (`Off` / `Light` / `Medium` / `Heavy`), inspect live framebuffer scaling (`HiDPI 2×` vs `LoDPI 1×`), and tune external monitor hardware sharpness via DDC.
- **System Colors** — Toggle macOS **Dark Mode**, **True Tone**, and **Night Shift** with a live **Night Shift Intensity** slider.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/display-mode.png" alt="Display Mode Subpanel" width="270" /><br />
      <sub><b>Display Mode & Favorites</b><br />Aspect filtering, HiDPI badges, refresh rate &amp; real link bit depth</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/image-adjustments.png" alt="Image Adjustments Subpanel" width="270" /><br />
      <sub><b>Image Adjustments</b><br />17 hardware 1D LUT &amp; compositor color controls</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/text-clarity.png" alt="Flexible Scaling and Text Clarity Subpanel" width="270" /><br />
      <sub><b>Flexible Scaling & Text Clarity</b><br />HiDPI override installer, macOS Font Smoothing &amp; DDC sharpness</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/system-colors.png" alt="System Colors Subpanel" width="270" /><br />
      <sub><b>System Colors</b><br />Dark Mode, True Tone, and Night Shift with intensity slider</sub>
    </td>
  </tr>
</table>

---

## Requirements

- **macOS 26.0+** (Liquid Glass UI & control metrics)
- **Apple Silicon** (`arm64`)
- **Xcode Command Line Tools** (`xcode-select --install`)

---

## Build & Install

```bash
git clone https://github.com/nassah221/betterdisplay-lite.git
cd betterdisplay-lite
./build.sh
open -a /Applications/DisplayControl.app
```

`build.sh` compiles all four Swift source files with `-O` directly into `/Applications/DisplayControl.app`, bundles `AppIcon.icns`, writes `Info.plist`, and ad-hoc signs the app bundle.

To start automatically on login, toggle **Launch at Login** in the menu bar popover (installs `~/Library/LaunchAgents/com.local.DisplayControl.plist`).

---

## CLI Usage

The app binary doubles as a headless CLI for automation, scripts, and keyboard launchers:

```bash
# Inspect all connected displays, active modes, bit depth, and system colors
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --status

# Set brightness (0–100) on external, builtin, or a specific display ID
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --set-brightness external 80

# Switch display resolution and HiDPI/LoDPI mode
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --set-mode external 2336 1314 hidpi

# Apply 1D LUT color adjustments: <target> <contrast> <gamma> <gain> <temp> (-50..50)
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --set-color external 10 0 0 -15

# Pin or unpin a favorite display mode
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --toggle-favorite builtin 1920 1243 hidpi

# Export a Flexible HiDPI display override plist to /tmp for inspection
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --write-override-plist

# Reset all displays to factory LUT and compositor defaults
/Applications/DisplayControl.app/Contents/MacOS/DisplayControl --reset
```

---

## Safety & Shortcuts

- **Global Panic Reset (`⌘⌥⇧R`)** — Immediately restores factory ColorSync LUT tables and removes all compositor overlays on every display.
- **UUID-Keyed Persistence** — All settings and favorite modes are keyed by hardware Display UUID (`CGDisplayCreateUUIDFromDisplayID`), so your configuration survives cable hotplugs and port swaps.
- **Built-in Backlight Protection** — Never scales the 1D LUT by brightness on built-in displays, keeping native brightness keys, True Tone, and XDR headroom untouched.

---

## Architecture

| File | Responsibility |
|---|---|
| [`DisplayControl.swift`](DisplayControl.swift) | Framework bridges (`CoreGraphics`, `SkyLight`, `CoreDisplay`, `DisplayServices`, `IOKit`, `CoreBrightness`), `DisplayManager`, `DDCController`, `CompositorOverlayManager`, `SystemColorsController`, `AppDelegate`, and CLI entrypoint |
| [`Components.swift`](Components.swift) | macOS 26 Liquid Glass UI primitives, `ArrowCursorNSSlider`, `CCSlider`, `CCExpandableSection`, hover overlays, and spring motion tokens |
| [`Subpanels.swift`](Subpanels.swift) | Drill-down views for Display Modes, Image Adjustments, Flexible Scaling & Text Clarity, and System Colors |
| [`MenuPopoverView.swift`](MenuPopoverView.swift) | `PopoverLayoutMetrics` and static-frame zero-jitter `MenuPopoverView` shell |
| [`build.sh`](build.sh) | Zero-dependency `swiftc` compiler script, bundle packager, and ad-hoc code signer |

---

## Disclaimer

DisplayControl interfaces with private macOS system frameworks (`SkyLight`, `CoreDisplay`, `DisplayServices`, `CoreBrightness`, and Apple Silicon `IOAVService`) to provide native hardware display control without external dependencies. Because private APIs can change across macOS releases, always use `⌘⌥⇧R` or `--reset` if a display ever needs a quick restore.

---

## License

Released under the [MIT License](LICENSE).
