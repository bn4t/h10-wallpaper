#!/bin/bash
# One foreground measurement session using the tools shipped with macOS.
# Starts and gracefully quits only the verified H10 copies launched in this run.
set -euo pipefail
export LC_ALL=C
umask 077
cd "$(dirname "$0")/.."
kit=$PWD
die() { echo "$*" >&2; exit 1; }
[[ "$(uname -s)" == Darwin ]] || die 'Run this test locally on a MacBook.'
[[ $# -eq 1 && -d "$1" ]] || die 'Pass the path to the installed H10.app.'
app=$(cd "$1" && pwd -P)
[[ "$app" == "$HOME/Applications/H10.app" || "$app" == /Applications/H10.app ]] || die 'Use the installed copy in ~/Applications or /Applications.'
# Each signed app revision has its own executable digest, including the signature.
actual=$(/usr/bin/shasum -a 256 "$app/Contents/MacOS/H10" | /usr/bin/awk '{print $1}')
case "$actual" in
    fdf075ea71ffffd209e4e0f45f0f4b9d676feee389df80072157481ef45de4bc) ;; # 1.0
    217de2449a87e4fe29f61867caedc62ca39f05a9d2bf4e88e4e06e389958c54d) ;; # 1.0.1
    *) die 'Unknown H10 executable. Verify the release before testing.' ;;
esac
/usr/bin/codesign --verify --strict "$app" || die 'macOS could not verify this build. Do not run it.'
session() { /usr/bin/osascript -l JavaScript "$kit/Energy/session.js" "$@" ; }
power_check() {
    local status
    status=$(session power)
    [[ "$status" == ready ]] || die "Cannot measure active playback ($status). Wait until the Mac can play on battery."
}
read_power() {
    /usr/sbin/ioreg -r -c AppleSmartBattery -d 1 -w 0 |
        /usr/bin/awk -v prefer="${source:-}" -f "$kit/Energy/battery.awk"
}
check_instance() {
    local found
    found=$(session find "$app")
    if [[ -n "$owned" ]]; then
        [[ "$found" == "$owned" ]] || die 'The playback process changed. Discard this run.'
    else
        [[ "$found" == absent ]] || die "Quit H10 before measuring the baseline. Detected $found."
    fi
}
owned=
launch_h10() {
    local found i
    check_instance
    # Standard user-default argument domain. No writes to H10 preferences.
    /usr/bin/open -g "$app" --args -PlaybackPreferences "$1" || die 'Launch failed. Check for a macOS launch alert.'
    for ((i=0; i<20; i++)); do
        found=$(session find "$app")
        if [[ "$found" =~ ^[1-9][0-9]*$ ]]; then owned=$found; return 0; fi
        [[ "$found" == absent ]] || die "Unexpected app instance ($found). Stop and inspect the open H10 app."
        /bin/sleep 1
    done
    die 'H10 did not launch. Check the macOS prompt in Finder.'
}
quit_own_h10() {
    local answer i
    [[ -n "$owned" ]] || return 0
    answer=$(session quit "$app" "$owned") || return 1
    if [[ "$answer" == requested || "$answer" == absent ]]; then
        for ((i=0; i<10; i++)); do
            if [[ "$(session find "$app")" == absent ]]; then owned=; return 0; fi
            /bin/sleep 1
        done
    fi
    echo 'Could not confirm that the test copy quit. Check H10 in the menu bar.' >&2
    return 1
}
check_instance
power_check
first=$(read_power) || die 'No reliable discharge reading. Unplug power and check battery telemetry. No result was estimated.'
source=${first%%,*}
mkdir -p "$kit/Results"
run=$(/usr/bin/mktemp -d "$kit/Results/Run.XXXXXX")
report="$run/samples.csv"
printf 'phase,mode,elapsed_seconds,signal,voltage_mV,discharge_mA,battery_W\n' >"$report"
echo "Using $source. Keep the desktop visible and brightness fixed. Leave the Mac unplugged."
echo "About 18 minutes. Press Control-C to cancel. Results will be in $run."
trap 'quit_own_h10 || true' EXIT
trap 'exit 130' INT TERM HUP
# This assertion expires with the sampler. It changes no persistent settings.
/usr/bin/caffeinate -di -w "$$" &
phase=0
for mode in Off Efficient Smooth Off Smooth Efficient Off; do
    phase=$((phase + 1))
    power_check
    echo "$phase/7   $mode"
    case "$mode" in
        Efficient) launch_h10 0 ;;
        Smooth) launch_h10 2 ;;
        Off) check_instance ;;
    esac
    /bin/sleep 30
    check_instance
    power_check
    start=$SECONDS
    # 25 endpoints span 24 five-second intervals. Keep sampling aligned to wall time.
    for ((j=0; j<=24; j++)); do
        wait_s=$((start + 5*j - SECONDS))
        if ((wait_s>0)); then /bin/sleep "$wait_s"; fi
        stamp=$SECONDS
        if ((stamp-start-5*j>2)); then die 'Sampling gap detected. Discard this run.'; fi
        row=$(read_power) || die 'Battery power or the discharge sensor changed. Discard this run.'
        printf '%d,%s,%d,%s\n' "$phase" "$mode" "$stamp" "$row" >>"$report"
    done
    power_check
    check_instance
    quit_own_h10 || die 'The test stopped because H10 did not quit.'
done
/usr/bin/awk -f "$kit/Energy/summary.awk" "$report" >"$run/summary.txt"
/bin/cat "$run/summary.txt"
