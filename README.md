# H10 · Quiet

A silent, one-minute loop of the view from V’s apartment in *Cyberpunk 2077*. H10 plays it behind your desktop icons on one Mac display. Quit from the menu bar to reveal your usual wallpaper.

**[Download H10 1.0.1 for Mac](https://github.com/bn4t/h10-wallpaper/releases/download/v1.0.1/H10-1.0.1-arm64.zip)** · [Release notes and checksums](https://github.com/bn4t/h10-wallpaper/releases/tag/v1.0.1) · Apple silicon · macOS 15 or later

<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="H10.app/Contents/Resources/Still.jpg">
  <img src="docs/quiet.gif" width="960" alt="A ceiling fan turns in V’s apartment as a neon billboard scrolls outside the window in Night City.">
</picture>

This is an unofficial fan work. CD PROJEKT RED has not approved or endorsed it. See the [fan content guidelines](https://www.cdprojektred.com/en/fan-content).

## Get started

1. Download and [verify the release](#verify-the-download). If you already use H10, quit it first. Move **H10.app** to your Applications folder, replacing the previous copy if needed.
2. Open H10 and look for **H10** in the menu bar. The app runs without a Dock icon. Choose **Check playback…** with the desktop visible if the scene appears still.
3. To start automatically, add the installed copy under **System Settings → General → Login Items & Extensions → Open at Login**. [Apple’s login item guide](https://support.apple.com/guide/mac-help/mtusr003/mac) covers adding and removing apps.

**Before you open it** — This build is ad hoc signed and has no Apple Developer ID or notarization. macOS may block it. Review the [verification steps](#verify-the-download) and only run it if you trust the source. Leave system protections enabled.

## Choose when it moves

For a full-resolution picture on a laptop, choose **Quality → Automatic**, enable **Pause on battery**, and leave **Pause when covered** checked. Unplugging freezes the current frame. Automatic and Smooth play at 3456 × 2160 on power, while Efficient freezes its smaller 1728 × 1080 frame.

When H10 starts on battery with playback paused, it displays a 3456 × 2160 still taken directly from the Smooth loop. Neither video needs to play. Playback resumes when power returns and the desktop is visible.

| Quality | On battery, if playback is enabled | On power |
| --- | --- | --- |
| Efficient (default) | 1728 × 1080 at 30 fps | 1728 × 1080 at 30 fps |
| Automatic | 1728 × 1080 at 30 fps | 3456 × 2160 at 60 fps |
| Smooth | 3456 × 2160 at 60 fps | 3456 × 2160 at 60 fps |

Select **Choose local video…** to try your own MP4, M4V or MOV for one session. **Return to Quiet** restores the bundled loops. See the [guide](H10%20Guide.txt) for display selection, troubleshooting and removal.

## Verify the download

Download both the ZIP and `SHA256SUMS` from the [release](https://github.com/bn4t/h10-wallpaper/releases/tag/v1.0.1). In the folder containing both files, run the checksum command before extracting the ZIP. Then check the extracted app.

```sh
shasum -a 256 -c SHA256SUMS
codesign --verify --deep --strict --verbose=2 H10.app
codesign -d --entitlements - H10.app
```

The checks confirm the archive matches the release and the signed bundle is intact. They cannot establish who built it. The app has sandbox and read-only user-selected file entitlements. It has no network entitlement.

## Measure battery use

The [optional battery test](START.md) compares both modes against three runs with H10 closed. It takes about 18 minutes and saves the readings locally. It measures whole-Mac discharge, so changes in background activity or display brightness can outweigh the wallpaper’s effect.

## What’s in this repository

H10 1.0.1 is distributed here as a compiled macOS app. The renderer source is unavailable in this distribution. The [benchmark scripts](Energy/) are readable and run with macOS tools. The [third-party notices](H10.app/Contents/Resources/Notices/THIRD-PARTY-NOTICES.md) cover bundled components. No separate license for the app or its artwork is supplied here.
