#!/bin/bash
# Offline tests using synthetic battery data only. Compatible with macOS Bash 3.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")"
fail() { echo "FAIL $*" >&2; exit 1; }
sample() {
    printf '  | "ExternalConnected" = %s\n  | "IsCharging" = %s\n  | "Voltage" = %s\n  | "InstantAmperage" = %s\n  | "Amperage" = -750\n' "$@"
}
for current in -1000 18446744073709550616 4294966296; do
    row=$(sample No No 12000 "$current" | awk -f battery.awk)
    [[ "$row" == 'InstantAmperage,12000,1000,12.000000' ]] || fail "current $current"
done
row=$(sample No No 12000 0 | awk -f battery.awk)
[[ "$row" == 'Amperage,12000,750,9.000000' ]] || fail "fallback"
if sample No No 12000 0 | awk -v prefer=InstantAmperage -f battery.awk; then fail "changed source"; fi
if sample Yes No 12000 -1000 | awk -f battery.awk; then fail "external power"; fi
if sample No Yes 12000 -1000 | awk -f battery.awk; then fail "charging"; fi
if sample No No 120 -1000 | awk -f battery.awk; then fail "voltage"; fi

fixture() {
    awk -v kind="$1" 'BEGIN {
        print "phase,mode,elapsed_seconds,signal,voltage_mV,discharge_mA,battery_W"
        split("Off Efficient Smooth Off Smooth Efficient Off",m," ")
        for(i=1;i<=7;i++) for(j=0;j<=24;j++) {
            if(kind=="short" && i==7 && j==24) exit
            # Interpolation cancels a small linear drift. Oscillation integrates to zero.
            ma=1000+(i-1)*5+(m[i]=="Efficient"?100:m[i]=="Smooth"?200:0)
            if(!(kind=="flat" && i==2)) ma+=(j%2==0 ? 1 : -1)
            if(kind=="noise" && i==4) ma+=400
            time=(i-1)*150+30+j*5
            if(kind=="gap" && i==3 && j==7) time+=4
            watts=ma/100
            if(kind=="corrupt" && i==2 && j==5) watts+=1
            printf "%d,%s,%d,InstantAmperage,10000,%d,%.6f\n",i,m[i],time,ma,watts
        }
    }'
}
summary=$(fixture normal | awk -f summary.awk)
[[ "$summary" == *"Estimated additional draw    +1.00 W"* ]] || fail "Efficient"
[[ "$summary" == *"Estimated additional draw    +2.00 W"* ]] || fail "Smooth"
summary=$(fixture noise | awk -f summary.awk)
[[ "$summary" != *"Estimated additional draw"* ]] || fail "baseline drift"
summary=$(fixture flat | awk -f summary.awk)
[[ "$summary" == *"Inconclusive. Average difference +1.00 W"* ]] || fail "flat phase"
[[ "$summary" == *"Estimated additional draw    +2.00 W"* ]] || fail "unaffected mode"
for kind in short corrupt gap; do
    if fixture "$kind" | awk -f summary.awk >/dev/null; then fail "$kind"; fi
done
echo "Battery parser and summary tests passed."
