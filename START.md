# H10 · Local MacBook test

This folder includes the personal Apple silicon build of H10, both Quiet videos and a separate battery test. Nothing installs or runs when you open this project.

## Open this folder on the Mac

1. In the ChatGPT desktop app, select **Codex**. Start a new chat with **Work in → This computer**. Open the extracted **H10 Mac Test** folder with **⌘O** if local folders are available.
2. Keep the normal approval prompts. You can paste this request into that local chat.

> Read START.md, inspect this kit, install the verified H10 app for my user and test playback. Then run the battery comparison when I am ready. Report the extra watts for each mode, explain uncertainty and leave H10 running in Efficient. Preserve my security settings and existing files.

3. Be available for the first launch, when macOS may ask you to decide whether you trust this personal build. See [H10 Guide](H10%20Guide.txt). You never need to send a password or set up remote login. The sampler needs no screen recording or accessibility permissions.

## Local session plan

**Check the host.** Confirm the shell is on the owner's Apple silicon Mac with macOS 15 or newer. Check the current H10 installation, the code and the scripts before taking action. The expected executable SHA-256 is `fdf075ea71ffffd209e4e0f45f0f4b9d676feee389df80072157481ef45de4bc`. Verify the bundle with Apple's `codesign --verify --strict --verbose=2 H10.app` and inspect the entitlements. A matching hash checks integrity. This build is ad hoc signed and has no Apple-verified developer identity or notarization.

**Install and launch.** Reuse an identical installed copy, or install the included H10.app under the user's own Applications folder with Finder or ditto. Preserve quarantine and other metadata. Leave a different installed app untouched and resolve any conflict with the owner. Open the installed app normally. If Gatekeeper blocks it, let the owner review the app and decide. Leave security protections enabled. Do not set a login item. Stop if verification fails or macOS reports damaged or malicious software.

**Validate before sampling.** Confirm the desktop moves and icons still work. The H10 menu has a four-second **Check playback…** diagnostic. Its CPU figure covers the app process alone. Check both Efficient and Smooth. Confirm that the Mac can play each mode on battery. If Computer Use is unavailable, ask the owner to confirm what they see. Quit H10 before the first baseline. Also check that the older Quiet script is stopped. Do not stop unrelated processes.

**Prepare the Mac.** Unplug power and powered docks, keep the lid open, use a fixed comfortable brightness, and show the desktop. Low Power Mode and serious thermal pressure pause H10. Let the owner decide when conditions are suitable. Leave other apps idle, minimize the chat window and avoid screen sharing, screen recording, video calls, indexing and background downloads during measurement. The Mac must remain unlocked and attended. The test temporarily prevents idle sleep with caffeinate. It never changes power settings.

**Run from the extracted folder** once the owner is ready. If the verified installation is in /Applications, use that path instead.

```sh
/bin/bash Energy/benchmark.sh "$HOME/Applications/H10.app"
```

Use one long-running shell session. Allow about 18 minutes. The test starts H10 with temporary quality arguments, then gracefully quits only the copy that it started. It stops on identity changes, loss of battery readings or power conditions that prevent playback. Use Control-C to cancel a terminal run. A partial run has no usable result.

**Report and restore.** Read the newest Results/Run.*/summary.txt and samples.csv. If H10 showed a pause badge, failed to move, the screen locked or the workload changed during the test, discard the comparison. Confirm that both modes actually played before treating the estimates as valid. Repeat only if appropriate. Reopen the installed app normally and select Efficient if requested. Keep the results local unless the owner chooses to share them.

## What the readings mean

Each of seven phases has 30 seconds to settle and 120 seconds of measurements. The order is Off, Efficient, Smooth, Off, Smooth, Efficient, Off. The sampler uses current and voltage from the built-in battery, preferring InstantAmperage and falling back to Amperage. It records only timing, test mode and electrical measurements. Voltage in mV times discharge current in mA divided by one million gives whole-Mac power in watts. Each phase is integrated over its actual sample intervals.

For each active phase, the report subtracts an interpolated baseline from the adjacent Off readings. The average of the two differences estimates the incremental cost of the wallpaper, including compositing and any difference in display content. It cannot isolate a single chip or process. The report marks an estimate inconclusive when either difference is nonpositive, their spread is as large as their mean, or the baseline range is at least that mean. This rule is a practical check for noisy readings. It does not establish a statistical confidence interval. Small changes may require longer measurements. If this Mac lacks usable battery sensors, use Activity Monitor's relative Energy Impact and make no wattage claim.

The unchanged H10 app was cross-built on Linux. The measurement scripts were checked with synthetic data and simulated app responses. Native launch, user interface and battery readings require this Mac. [OpenAI's local mode guide](https://developers.openai.com/codex/environments/modes/) explains where each chat runs.
