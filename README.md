# H10 · Quiet

![Quiet wallpaper](H10.app/Contents/Resources/Banner.jpg)

This private archive preserves the H10 1.0 Mac test kit. It contains the compiled app, both silent one-minute video loops, the guide and a battery benchmark. The download did not include the renderer source.

| Mode | Resolution | Frame rate |
| --- | --- | --- |
| Efficient (default) | 1728 × 1080 | 30 fps |
| Smooth | 3456 × 2160 | 60 fps |

## Run on an Apple silicon Mac

Use macOS 15 or later. Clone the repository to preserve the executable bit. From the repository root, check the bundle and compare the executable hash with the one below.

```sh
codesign --verify --strict --deep --verbose=2 H10.app
shasum -a 256 H10.app/Contents/MacOS/H10
```

Expected SHA-256 from the kit is `fdf075ea71ffffd209e4e0f45f0f4b9d676feee389df80072157481ef45de4bc`. The app is ad hoc signed. These checks verify consistency with the kit and do not authenticate a publisher.

Copy H10.app to your Applications folder and open it. Use **H10** in the menu bar to change quality, check playback, or quit and reveal the original wallpaper. See the [guide](H10%20Guide.txt) for display and power options.

## Compare battery use

Review [the test plan](START.md) and quit H10. With the desktop visible, the Mac unplugged and brightness held steady, run the following from the repository root.

```sh
/bin/bash Energy/benchmark.sh "$HOME/Applications/H10.app"
```

The test takes about 18 minutes and temporarily prevents idle sleep. It compares whole-Mac battery discharge with H10 off and in each playback mode. Keep other activity steady. Results stay in the ignored `Results/` folder. Reopen H10 when finished.
