# The three Off readings bracket two trials, one in each order.
# Compare each video to the line between the neighboring Off midpoints.
function absval(x) {return x<0 ? -x : x}
function invalid() {bad=1;exit 2}
function delta(i,   left,right,frac) {
    left=(i<4 ? 1 : 4)
    right=left+3
    frac=(mid[i]-mid[left])/(mid[right]-mid[left])
    return watts[i]-(watts[left]+frac*(watts[right]-watts[left]))
}
function pair(title,i,j,   a,b,d) {
    a=delta(i);b=delta(j);d=(a+b)/2
    printf "\n%s\n", title
    printf "  Whole Mac average    %.2f W\n", (watts[i]+watts[j])/2
    printf "  Two on-off changes   %+.2f W and %+.2f W\n", a,b
    if (!changes[1] || !changes[4] || !changes[7] || !changes[i] || !changes[j] ||
        a<=0 || b<=0 || d<=spread || absval(a-b)>=d) {
        printf "  Inconclusive. Average difference %+.2f W. Repeat under steadier conditions.\n",d
    } else {
        printf "  Estimated additional draw    %+.2f W\n",d
        printf "  Added energy over one hour of the same use    %.2f Wh\n",d
    }
}
BEGIN {FS=",";split("Off Efficient Smooth Off Smooth Efficient Off",expected," ")}
NR==1 {
    if ($0!="phase,mode,elapsed_seconds,signal,voltage_mV,discharge_mA,battery_W") invalid()
    next
}
{
    indexPhase=1+int((NR-2)/25)
    if (NF!=7 || $1!=indexPhase || $2!=expected[indexPhase] || indexPhase>7) invalid()
    if ($3 !~ /^[0-9]+$/ || ($4!="Amperage" && $4!="InstantAmperage")) invalid()
    if (NR==2) signal=$4
    if ($4!=signal || $5 !~ /^[0-9]+$/ || $6 !~ /^[0-9]+$/ || $7 !~ /^[0-9]+[.][0-9]+$/) invalid()
    if ($5<3000 || $5>30000 || $6<=0 || $6>40000 || $7<0.05 || $7>240 || absval($5*$6/1e6-$7)>0.000002) invalid()
    i=indexPhase
    n[i]++
    if(n[i]==1) {
        first[i]=$3
        if(i>1 && ($3-prevTime<29 || $3-prevTime>75)) invalid()
    } else {
        if ($5!=prevVoltage || $6!=prevCurrent) changes[i]++
        dt=$3-prevTime
        if(dt<3 || dt>7) invalid()
        integral[i] += dt*(prevWatts+$7)/2
    }
    last[i]=$3;prevTime=$3;prevWatts=$7;prevVoltage=$5;prevCurrent=$6
}
END {
    if(bad || NR!=176) { print "Incomplete or inconsistent measurements. No estimate.";exit 2 }
    for(i=1;i<=7;i++) {
        duration=last[i]-first[i]
        if(n[i]!=25 || duration<118 || duration>122) { print "Invalid sample duration.";exit 2 }
        mid[i]=(first[i]+last[i])/2
        watts[i]=integral[i]/duration
    }
    lo=hi=watts[1]
    for(i=4;i<=7;i+=3){ if(watts[i]<lo)lo=watts[i];if(watts[i]>hi)hi=watts[i] }
    spread=hi-lo
    print "H10  /  MacBook battery test"
    printf "Battery signal  %s   |   7 windows of about 120 seconds each\n",signal
    printf "H10 off    %.2f W, %.2f W, %.2f W    |    range %.2f W\n",watts[1],watts[4],watts[7],spread
    printf "Voltage or current changes across each phase (24 intervals)  "
    for(i=1;i<=7;i++) printf "%d%s",changes[i]+0,(i==7 ? "\n" : ", ")
    print "Repeated readings can reflect slow battery sensor updates."
    pair("Efficient  /  30 fps",2,6)
    pair("Smooth  /  60 fps",3,5)
    print "\nThese are whole-device comparisons. Confirm that both videos moved as intended."
    print "Pauses, brightness changes or other workloads invalidate the comparison."
    print "Flat readings, inconsistent repeats or baseline drift can make the test inconclusive."
    if(signal=="Amperage") print "The battery reports averaged current. Sensor lag may soften short-term differences."
}
