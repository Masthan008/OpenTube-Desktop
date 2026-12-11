<div align="center">
  <img src="Assets/logo.png" alt="OpenTube Desktop" width="96" height="96">
  <h1>OpenTube Desktop</h1>

  **A privacy-respecting YouTube and YouTube Music client with a native, fully local recommendation engine.**

  OpenTube Desktop is the desktop companion to [OpenTube for Android](https://github.com/Masthan008/OpenTube), built with Rust, Tauri 2, React 19, and TypeScript.

  <p>
    <a href="https://github.com/Masthan008/OpenTube-Desktop/releases"><img src="https://img.shields.io/badge/Download-Windows%20%7C%20macOS%20%7C%20Linux-FF0033?style=flat-square" alt="Download Desktop"></a>
    <img src="https://img.shields.io/badge/Built%20with-Rust%20%C2%B7%20Tauri%202-orange?style=flat-square" alt="Built with Rust and Tauri 2">
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0"></a>
  </p>

  [**Downloads**](https://github.com/Masthan008/OpenTube-Desktop/releases) · [**Nightly Builds**](https://github.com/Masthan008/OpenTube-Desktop/releases/tag/nightly) · [**Official Website**](https://open-tube-website.vercel.app/) · [**Android App**](https://github.com/Masthan008/OpenTube)
</div>

> OpenTube Desktop is under active development. Features and storage formats may change before the first stable release.

---

## Features

- Native video playback with quality and codec selection, SABR/DASH/HLS support, chapters, subtitles, playback speed, queues, mini-player, and Picture-in-Picture.
- YouTube Music home, search, artists, albums, playlists, queue management, synchronized lyrics, repeat, shuffle, and equalizer controls.
- A dedicated Shorts feed with comments, descriptions, saved Shorts, looping, auto-next, and timed scrolling modes.
- Local subscriptions, playlists, Watch Later, likes, albums, video and music history, Continue Watching, and regional Explore feeds.
- Channel pages with videos, Shorts, playlists, community posts, comments, and live chat support.
- SponsorBlock, DeArrow, Return YouTube Dislike, and Discord Rich Presence integrations.
- Imports from OpenTube/Flow backups, Google Takeout, NewPipe, LibreTube, FreeTube, and OPML.

### FlowNeuro

FlowNeuro is OpenTube's native local recommendation engine. It learns from watches, skips, likes, dislikes, searches, topic preferences, and creator affinity, and ranks content on your device without sending a recommendation profile to an external server.

The Control Center lets you inspect topic weights, time-based patterns, channel memory, learning activity, and blocked content. You can export, import, reset, or temporarily pause learning with Deep Flow mode.

---

## Privacy and security

- No Google account is required, and OpenTube contains no advertising or analytics SDK.
- History, settings, library data, and recommendation state are stored locally in SQLite.
- Tauri permissions are restricted to the main window and the OS, dialog, and external-link capabilities the app uses.
- A strict Content Security Policy blocks arbitrary scripts, frames, objects, and remote application code.
- Rust validates search terms, video IDs, channel IDs, browse IDs, and continuation tokens before network requests.
- Media is relayed through a tokenized loopback-only proxy instead of exposing a public local server.
- BotGuard and PO-token handling run through a native hidden WebView, with a packaged Node script retained only as a compatibility fallback.

OpenTube still contacts YouTube and optional services such as SponsorBlock, DeArrow, Return YouTube Dislike, and configured lyrics providers when their features are used.

---

## Downloads and supported systems

Release builds are published through [GitHub Releases](https://github.com/Masthan008/OpenTube-Desktop/releases).

- **Stable:** reviewed releases intended for normal use.
- **Beta / RC:** public GitHub prereleases for wider testing.
- **Nightly:** automatic snapshots from `main`.

| Platform | Supported versions | Architectures | Packages |
| --- | --- | --- | --- |
| Windows | Windows 10 22H2, Windows 11 | x64, ARM64 | NSIS installer |
| macOS | macOS 13 Ventura or later | Intel x64, Apple Silicon | DMG |
| Linux | Ubuntu 22.04+, Debian 12+, and comparable modern distributions | x64, ARM64 | AppImage, `.deb`, `.rpm` |

Linux builds require a compatible glibc, GTK 3, and WebKitGTK 4.1 environment. Legacy 32-bit systems are not supported.

### Opening OpenTube on macOS

OpenTube isn't signed with an Apple Developer ID or notarized yet, so the first launch is blocked with a message such as "Apple could not verify OpenTube is free of malware" or "OpenTube is damaged and can't be opened". To open it:

1. Open the DMG and drag OpenTube into your Applications folder. OpenTube can only update itself from there.
2. In Terminal, remove the download mark macOS puts on the app:

   ```sh
   xattr -dr com.apple.quarantine /Applications/OpenTube.app
   ```

3. Open OpenTube as usual.

Without Terminal: try to open OpenTube once, then go to **System Settings > Privacy & Security**, scroll down to the message about OpenTube and click **Open Anyway**. Updates OpenTube installs itself don't need this again.

### Linux packaging & Flatpak note

OpenTube Desktop distributes signed AppImage, `.deb`, and `.rpm` packages directly on [GitHub Releases](https://github.com/Masthan008/OpenTube-Desktop/releases). Upstream FlatPark packaging metadata (`io.github.aedev.flow.desktop`) targets the upstream repository; OpenTube Desktop uses the official packages attached to this repository's releases.

### Linux media codecs

On Linux, video decoding goes through WebKitGTK and the system GStreamer plugins (Windows and macOS ship their own decoders). If audio plays but video stays frozen on a spinner, a video decoder is missing.

- **AppImage** — bundles the required GStreamer codec plugins (including `gst-libav` for H.264); no system codec packages are needed.
- **`.deb`** — declares the codec plugins as dependencies. Install with `sudo apt install ./Flow_*.deb` so they are pulled in automatically.
- **`.rpm`** — the freely licensed plugins are hard dependencies. On Fedora, a full H.264 decoder is only available through [RPM Fusion](https://rpmfusion.org/Configuration) for patent reasons (Fedora's own OpenH264 can't decode most YouTube video): enable RPM Fusion and run `sudo dnf swap ffmpeg-free ffmpeg --allowerasing` and `sudo dnf install gstreamer1-plugin-libav`, or use the AppImage instead. Without it, OpenTube Desktop plays VP9, which Fedora always has.

### Linux startup crashes and blank windows

If the app opens to a blank or white window, that is usually the WebKitGTK DMABUF renderer failing on your graphics stack (common with NVIDIA proprietary drivers and some Wayland sessions). OpenTube Desktop disables it automatically and, if a launch still fails to render, **escalates GPU workarounds on the next launch on its own**: first forcing software compositing (`WEBKIT_DISABLE_COMPOSITING_MODE=1`), then falling back to X11/XWayland (`GDK_BACKEND=x11`). A clean launch resets this. You can still override any of these yourself — for example `WEBKIT_DISABLE_DMABUF_RENDERER=0` to re-enable the DMABUF renderer.

If the app aborts on startup with `Could not create default EGL display: EGL_BAD_PARAMETER` (seen on some Arch-family / Mesa systems with the **AppImage**), that is a known Tauri AppImage packaging issue: a bundled `libwayland` client library conflicts with your system's newer Mesa/EGL stack. As an interim workaround, delete the bundled Wayland libraries and run the extracted app:

```sh
./Flow_*_linux_amd64.AppImage --appimage-extract
rm squashfs-root/usr/lib/*wayland*so*
./squashfs-root/AppRun
```

The `.deb` and `.rpm` packages use the system's libraries and avoid this class of issue; prefer those when the AppImage fails.

---

## Development

Requirements: Node.js 22.12+, pnpm 11.9+, stable Rust, and the [Tauri 2 prerequisites](https://v2.tauri.app/start/prerequisites/) for your operating system.

```sh
pnpm install --frozen-lockfile
pnpm tauri dev
```

Build packages for the current operating system:

```sh
pnpm test
pnpm build
pnpm tauri build
```

Windows, Linux, and macOS packages are built natively and signed via the tagged GitHub Actions release workflow (`refs/tags/v*`).

---

## License

OpenTube Desktop is free software licensed under the [GNU General Public License v3.0](LICENSE).

This license requires that any project using OpenTube's source code, including the FlowNeuro engine, must also be released as open source under GPLv3. It may not be used in a proprietary or closed-source application.

Copyright © 2026 Masthan
Based on Flow Desktop (Copyright © 2025–2026 A-EDev)
