# Compare H10 battery use

This optional MacBook test measures how the whole Mac’s discharge changes while each wallpaper plays. It includes the display, video decoding and other apps. For a quick check of just the H10 process, use **H10 → Check playback…** instead.

![Three off phases bracket two passes of Efficient and Smooth in opposite orders](Timeline.png)

## Prepare

1. [Install and verify H10 1.0 or 1.0.1](README.md#verify-the-download) in your own Applications folder or in `/Applications`. Download the repository for the [Energy scripts](Energy/) if you installed just the app.
2. Unplug power and powered docks. Keep the display awake, the desktop visible and brightness steady. Avoid calls, other videos, file transfers and CPU-intensive tasks.
3. Check playback on battery with **Pause on battery** unchecked. Note your usual settings first. Low Power Mode, thermal pressure or a covered desktop can pause playback. Check both modes, return to Quiet if using a custom video, then quit H10.

## Run

In Terminal, from the repository root, choose the command that matches your installation.

```sh
/bin/bash Energy/benchmark.sh "$HOME/Applications/H10.app"
```

For a system-wide installation, use `/bin/bash Energy/benchmark.sh /Applications/H10.app`.

The script checks the app signature and executable hash before launching. It supplies temporary quality arguments to each test instance. During the test, H10 plays on battery even if you normally pause it there. The script uses `caffeinate` to prevent idle sleep for the duration of the run. It does not change persistent power settings.

Allow about 18 minutes. Each phase settles for 30 seconds, followed by 120 seconds of readings. Stay nearby and leave the Mac unlocked. Press Control-C to stop early. Discard an interrupted run or any comparison where playback paused or the workload changed.

**Afterward**, reopen H10 and restore your usual settings, including **Pause on battery** if you use it.

## Interpret the results

Each run creates an ignored `Results/Run.*/` directory. `samples.csv` contains phase, mode, elapsed time, sensor name, voltage, discharge current and watts. `summary.txt` reports the comparison. These files stay local.

The script polls the built-in battery every five seconds. It uses `InstantAmperage` where available, otherwise `Amperage`. Some Macs refresh these readings much less frequently. Twenty-five polls may represent only a few sensor updates.

The calculation multiplies millivolts by milliamps and divides by one million to obtain watts. It integrates the readings over time and compares each active phase with a baseline interpolated between the two nearest off phases. The two differences for each mode are averaged.

The summary treats a mode as inconclusive if either difference is zero or negative, if the two differences disagree by at least their mean, or if the baseline range reaches their mean. A negative difference cannot establish that playback saves energy. The consistency test does not provide a confidence interval. If a phase has no change in either voltage or current, comparisons relying on that phase are marked inconclusive.

## Check the sampler without running H10

Run `/bin/bash Energy/test.sh` from the repository root. It tests the battery parser and summary with synthetic readings. It does not open H10, query the battery or change power settings.
