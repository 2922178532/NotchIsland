# NotchIsland · 刘海岛

[简体中文](README.md)

Drop files, images, text and links at the top of your Mac screen, then drag them into another app. While you listen to music, the same space shows **synced QQ Music lyrics**. Lyrics step aside when you drag a file or open the shelf.

[![Latest release](https://img.shields.io/github/v/release/2922178532/NotchIsland?label=Latest%20release&color=black)](https://github.com/2922178532/NotchIsland/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/2922178532/NotchIsland/ci.yml?branch=main&label=CI&color=black)](https://github.com/2922178532/NotchIsland/actions/workflows/ci.yml)
![Platform](https://img.shields.io/badge/Platform-macOS%2014%2B-black)
![Architecture](https://img.shields.io/badge/Architecture-Universal%20(arm64%20%2B%20x86__64)-black)
[![License](https://img.shields.io/badge/License-MIT-black)](LICENSE)

**[Download latest release →](https://github.com/2922178532/NotchIsland/releases/latest)** · [Quick start](#quick-start)

<div align="center">
  <img src="docs/images/expanded.png" width="760" alt="Expanded shelf with file, image and text filters and a handle for dragging multiple items">
</div>

**[File staging](#file-staging) · [QQ Music lyrics](#qq-music-lyrics) · [Clipboard history](#clipboard) · [Menu bar and power](#menu-bar-and-power) · [Privacy](#data--privacy)**

## Quick start

1. Download the universal `.dmg` from [GitHub Releases](https://github.com/2922178532/NotchIsland/releases/latest). Quit any previous version, then drag **NotchIsland** (刘海岛) into Applications.
2. Open the app. Drag a file from Finder to the top center of the screen and release. Switch to an email or chat window, press `⌃⌥Space` to open the shelf, and drag the card into your message.
3. Click the menu bar tray icon or the gear in the shelf to choose a drop target, enable clipboard history or turn on QQ Music lyrics.

Requires **macOS 14 or later**. The download includes Apple silicon and Intel builds. On a Mac without a notch, use the top center of the screen. If macOS blocks the first launch, verify the download source and see [Apple’s guide](https://support.apple.com/guide/mac-help/mh40616/mac).

## QQ Music lyrics

[Starting in v1.1.0](https://github.com/2922178532/NotchIsland/releases/tag/v1.1.0), select **显示 QQ 音乐歌词** in settings and play a track in QQ Music. Lyrics are off by default. The app remembers your choice across launches. QQ Music’s own desktop lyrics can stay off.

<div align="center">
  <img src="docs/images/lyrics.png" width="370" alt="Orange lyrics with the current syllables raised and highlighted">
  <img src="docs/images/controls.png" width="370" alt="Hover controls for previous track, play or pause, and next track">
</div>

| To… | How |
| --- | --- |
| Pause, resume or skip | Hover over the lyrics and click a playback button. Move away to see the lyrics again |
| Change the color or glow | Right-click the lyrics to pick a preset or custom color. Choose off, soft, standard or strong under 玻璃散射 |
| Correct the timing or match | Open 歌词设置 to advance or delay by 0.5 seconds per step, reset the offset or retry matching |
| Get a file or check power draw | Move up from the lyrics to the notch or press `⌃⌥Space`. Lyrics return when the shelf closes |

For live recordings, the app checks the concert album and track duration. Timed words rise and brighten as you listen, with a soft glow that follows the vocals. When only line timing is available, each line advances as a unit. If there’s no match, you’ll see the title and artist. Matching uses online services listed under [Data & privacy](#data--privacy).

## File staging

| Action | Result |
| --- | --- |
| `⌃⌥Space` | Open or close the shelf |
| `⌃⌥C` | Save the current clipboard contents and open the shelf |
| Drag for about 0.35 seconds | A drop target appears. Move into it and release to save |
| Hover over a card for about 0.3 seconds | Preview text, an image or a document. Unsupported files show an icon |
| Double-click or right-click | Double-click to open. Right-click to check expiration, copy, reveal in Finder or remove |
| Drag a single card out | Copy a file or image, or insert the contents of a text or link card directly |
| Drag the handle at the bottom | Copy all items in the current filter as files. The originals on the shelf stay in place |

**Want a shorter drag?** Under 拖入接收入口, choose 光标旁悬浮卡. The floating card stays where it first appears, so you can move into it and release. Choose 刘海下拉色卡 for a drop target below the notch. Both appear only during an actual drag.

<details>
<summary><b>More UI details</b></summary>

The top-right of the panel shows, in order: power badge, copy all, clear, pin, settings, and collapse. Click the **pin** to keep the panel expanded when the mouse leaves.

When NotchIsland holds more than one content type, **category filters** appear above the panel (All / Files / Images / Text). The "take all" handle at the bottom follows the current filter.

Hotkeys are registered via Carbon and do not require Accessibility. If a shortcut is taken by another app, the menu item is marked "shortcut in use". To change shortcuts, edit the two `Shortcut` definitions at the end of `Sources/NotchIsland/Core/HotKeyManager.swift`.

</details>

## Clipboard

Press `⌃⌥C` to save one item. For a draggable history, turn on **自动收存剪贴板内容** (off by default). Files, screenshots, text and links you copy from then on appear as cards. Right-click a card to copy its contents, or use the copy button at the top right to copy all staged items as files.

Auto-collect skips private or transient content, consecutive duplicates and items in the app’s own storage folder. It accepts up to 10 files per copy and skips anything copied before you enabled it.

## Menu bar and power

Open the shelf to access menu bar icons hidden by the notch. Click the power badge to see battery life, energy use by app and 24-hour history.

<details>
<summary><b>Menu bar settings</b></summary>

Click the tray icon (or the gear on the island) to open settings:

- **Retention** defaults to 7 days. Choose 1, 3, 7, 14 or 30 days, or keep items indefinitely. The app clears expired items at startup, on wake and while running.
- **Confirm before clearing** is on by default. On the shelf, click again within 3 seconds to confirm. The menu command opens a confirmation dialog.
- **QQ Music lyrics** adds timing, color and glow controls under 歌词设置 when enabled.
- **Hover expand delay**: Instant / 0.1 / 0.25 / 0.5 / 1 s (default 0.25 s).
- **Idle appearance** defaults to collapsed. You can keep power draw visible while idle. When lyrics occupy the notch, open the shelf to see power and item counts.
- **Drop target location** offers a card below the notch or beside the pointer.
- **Auto-collect clipboard contents** is off by default and supports files, images, text and links.
- **Drop sound** offers nine system sounds or silence. The default is Tink. Selecting a sound plays a preview.
- **Show icons hidden by the notch**: Master toggle for menu bar icon recovery (on by default).
- **Restore "Don't show again" icons**: Clear your right-click exclusion list.
- **Hide in fullscreen apps**: Collapse the island when an app goes fullscreen (on by default). Hotkey or menu invocation temporarily overrides this. Automatically disabled if the menu bar is set to auto-hide.
- **Launch at login**: Requires the app to be in Applications.
- **Move to Applications folder**: One-click copy and restart; this option hides itself when done.

</details>

<details>
<summary><b>Menu bar icons hidden by the notch</b></summary>

The "Under notch" row in the expanded panel lists all status bar icons swallowed by the notch (including Control Center modules):

- **Left-click**: Same as clicking the original menu bar icon—the island collapses to free the top edge, and the icon's menu opens in place without moving your mouse.
- **Right-click**: Action menu (Open menu / Activate app / Quit app / Don't show this icon). "Quit" is especially useful for background apps whose icons you can't see.
- **Live status**: Status text starting with numbers (e.g. power meter "12.3 W") appears next to the icon; hover for other info.

Notes:

- When third-party apps are hidden, the system zeroes their icon window position, so the row shows the app icon rather than the exact menu bar glyph—clicks still work.
- Per-app right-click menus cannot be forwarded: hidden icons have no valid screen position, and the accessibility layer only exposes a press action.
- Scanning runs concurrently in the background (250 ms timeout per process); dozens of apps typically finish in ~1 s, with "Scanning menu bar…" shown meanwhile.

</details>

<details>
<summary><b>Power monitoring</b></summary>

Power features are integrated from MIT-licensed [JuiceFlow](https://github.com/imadhy/juice-flow) ([Chinese fork](https://github.com/2922178532/JuiceFlow-Chinese)), with self-update and a standalone menu bar entry removed.

- **Hover notch**: When lyrics are hidden, shows current system power (SMC `PSTR` / `PPBR` sensors, no permission needed) and staged file count along the bottom edge.
- **Dashboard**: Open via the power badge—battery ring, remaining runtime estimate, energy impact ranking, 24 h history, today's top consumers.
- **Precise mode**: Enable Apple `powermetrics` in the dashboard (real watts, GPU, system processes). First enable asks for admin password once to create a **powermetrics-only** sudo rule; remove it anytime in settings.
- **Alerts**: Notifications when an app draws abnormally on battery; sensitivity in "Power monitoring settings…".
- Battery reads every 3 s (IOKit, minimal overhead); process sampling drops to every 30 s when the dashboard is closed.

</details>

## Data & privacy

File staging, clipboard data and power history stay on your Mac. The app does not send them to lyrics services. It has no telemetry or automatic update checks.

**Only when lyrics are enabled**, the app reads local QQ Music playback metadata and queries QQ Music by track, album or artist. It requests QRC or TTML lyrics by song ID from [ITAPI](https://itapi.top/docs/QQMusicLyric/) and [AMLL](https://github.com/amll-dev/amll-ttml-db). These services can identify the track. Turning lyrics off stops polling and lyric requests.

<details>
<summary><b>Permissions</b></summary>

File staging, shortcuts and displaying lyrics work without Accessibility access.

| Permission | When needed |
| --- | --- |
| Accessibility | Operate hidden menu bar icons or use playback controls with the Chinese QQ Music menu |
| Screen Recording | Optional for showing the actual Control Center module icons. Otherwise the app icon appears |
| Notifications | Optional for power alerts |
| Administrator authorization | Optional for setting up the dedicated `powermetrics` rule in precise mode |

</details>

### Local storage locations

```
~/Library/Application Support/NotchIsland/
├── index.json          # Metadata for staged items
└── Items/<UUID>/<original filename>

~/Library/Application Support/JuiceFlow/
└── history.sqlite      # Power history
```

Dropped files are **copied** here, so moving or deleting originals does not affect NotchIsland copies. Staged content uses disk space and is auto-cleaned after 7 days by default. Use "Open staging folder" in the menu to inspect.

With [auto-collect clipboard](#clipboard) enabled, copied content is written to the same directory. The app honors macOS `ConcealedType` / `TransientType` to skip password-manager content, but **sensitive text not correctly marked by the source app may still be stored in plain text**—if you often copy passwords, keys, or tokens, keep this toggle off (default).

## Known limitations

- Prebuilt binaries are universal, but the Intel slice is only cross-compiled—never verified on real hardware.
- Liquid Glass requires macOS 26 or later. Lyric availability depends on the provider, player and system media interfaces.
- Download updates manually from [Releases](https://github.com/2922178532/NotchIsland/releases/latest). You may need to grant permissions again if the signing identity changes.
- [Report an issue](https://github.com/2922178532/NotchIsland/issues). For lyrics problems, include the title, artist, album and recording version.

## Development and troubleshooting

<details>
<summary><b>Build from source</b></summary>

The app runs on macOS 14 and later. To compile the Liquid Glass views, use Xcode or Command Line Tools with the macOS 26 SDK or later.

```bash
git clone https://github.com/2922178532/NotchIsland.git
cd NotchIsland
./build.sh                 # Output: dist/刘海岛.app
open dist/刘海岛.app
```

The first packaging run downloads a pinned [MediaRemoteAdapter](https://github.com/ungive/mediaremote-adapter) source archive, verifies its SHA-256 and caches it. Test lyrics in the packaged app. A plain `swift build` omits this component.

Use `./build.sh debug` for a debug build. By default only the host architecture is compiled; set an environment variable to produce a universal binary (arm64 + x86_64, roughly double the build time):

```bash
NOTCHISLAND_UNIVERSAL=1 ./build.sh
```

To sign with your own developer certificate:

```bash
NOTCHISLAND_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./build.sh
```

For repeated local builds, save the fixed certificate name or fingerprint as one line in `.local-signing-identity` (ignored by Git). Local builds reuse it, the environment variable takes precedence, and CI ignores the file. An unavailable certificate fails the build instead of silently falling back to ad-hoc signing. Apple Development certificates are for local development; public distribution should use Developer ID Application signing and notarization.

Run tests for drag and drop, storage, lyric timing, live recordings and power metrics.

```bash
swift test
```

</details>

<details>
<summary><b>Troubleshooting</b></summary>

Check whether notch geometry is detected correctly:

```bash
"/Applications/刘海岛.app/Contents/MacOS/NotchIsland" --diagnose
```

Prints screen size, safe areas, and computed island attachment rect for each display.

To preview the expanded UI without moving the mouse, or verify hotkey registration:

```bash
NOTCHISLAND_AUTOEXPAND=1 NOTCHISLAND_DEBUG=1 "/Applications/刘海岛.app/Contents/MacOS/NotchIsland"
```

If status bar icon detection looks wrong, run these diagnostics in a terminal with Accessibility (requires Accessibility permission):

```bash
swift scripts/menubar-diagnose.swift   # Window level: status bar windows off-screen
swift scripts/ax-diagnose.swift        # Accessibility level: status item positions per app
```

After editing `scripts/make-icon.swift`, regenerate the app icon:

```bash
swift scripts/make-icon.swift
```

</details>

<details>
<summary><b>Code structure</b></summary>

Swift Package Manager builds the app. The bundle includes a playback metadata reader for lyrics.

```
Sources/NotchIsland/
├── Lyrics/         QQ Music playback, lyric matching, display and controls
├── App/            Entry point, menu bar, global hotkeys, scheduled cleanup
├── Core/
│   ├── ScreenGeometry.swift    Notch position and size detection
│   ├── NotchModel.swift        Island state, sizing, window geometry
│   ├── Preferences.swift       User preferences
│   └── HotKeyManager.swift     Global shortcuts
├── Window/
│   ├── NotchPanel.swift            Borderless floating panel
│   ├── NotchWindowController.swift Mouse tracking, state transitions, fullscreen yield
│   └── DropContainerView.swift     Drop target
├── Shelf/
│   ├── ShelfStore.swift         Staged file storage, metadata, expiry cleanup
│   ├── PasteboardImporter.swift Pasteboard parsing (drag + hotkey)
│   └── ClipboardWatcher.swift   Clipboard auto-collect
├── MenuBar/
│   ├── MenuBarItemMonitor.swift    Scan icons hidden by the notch
│   └── MenuBarPermissions.swift    Accessibility / Screen Recording
├── Power/
│   └── PowerCenter.swift   Power service container and dashboard window
├── JuiceFlow/      Power monitoring from JuiceFlow (SMC, process sampling, history, alerts, UI)
└── UI/             SwiftUI views

Tests/NotchIslandTests/  Tests for drag and drop, storage, lyrics and power metrics
```

File drops take priority over lyrics. As soon as the app recognizes an external drag, lyrics and controls disappear, even before the drop target appears. They return once the drag ends and the shelf has collapsed.

</details>

## Roadmap

- Customizable hotkey combinations in the UI
- Manual sort and grouping for staged items

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for the dev setup, code style, and submission checklist.

For usage questions, "is this a bug?" uncertainty, or half-formed ideas, use [Discussions](https://github.com/2922178532/NotchIsland/discussions) instead.

## Acknowledgments

[MediaRemoteAdapter](https://github.com/ungive/mediaremote-adapter) provides QQ Music playback information. Thanks to the [AMLL contributors](https://github.com/amll-dev/amll-ttml-db) for the timed lyrics.

Power monitoring is ported from [Imad El Hitti](https://github.com/imadhy)'s [JuiceFlow](https://github.com/imadhy/juice-flow),
released under MIT; original copyright remains with the author. Code under `Sources/NotchIsland/JuiceFlow/` comes from that project.

## License

NotchIsland is released under [MIT](LICENSE). Third-party code and licenses are listed in
[THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md).
