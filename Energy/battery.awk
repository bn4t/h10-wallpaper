# Read only these top-level properties from ioreg's AppleSmartBattery service.
# No raw registry information or device identifiers are written to disk.
function current(s,   a) {
    if (s !~ /^-?[0-9]+$/) return 0
    # Some drivers print a negative mA measurement as unsigned 64- or 32-bit.
    # Subtract only the suffix so a floating-point awk never loses low bits.
    if (length(s)==20 && substr(s,1,12)=="184467440737") a=substr(s,13)+0-9551616
    else if (length(s)==10 && s+0 > 4294900000) a=s+0-4294967296
    else a=s+0
    if (a >= 0 || a < -40000) return 0
    return -a
}
{
    line=$0
    sub(/^[|[:space:]]*/, "", line)
    if (line !~ /^"(Voltage|Amperage|InstantAmperage|ExternalConnected|IsCharging)"[[:space:]]*=/) next
    split(line,a,/"/)
    key=a[2]
    sub(/^[^=]+=[[:space:]]*/, "", line)
    sub(/[[:space:]]+$/, "", line)
    values[key]=line
}
END {
    if (values["ExternalConnected"] !~ /^(No|False|false|0)$/ ||
        values["IsCharging"] !~ /^(No|False|false|0)$/) exit 2
    if (values["Voltage"] !~ /^[0-9]+$/) exit 3
    v=values["Voltage"]+0
    if (v<3000 || v>30000) exit 3
    source=prefer
    if (source=="") {
        if(current(values["InstantAmperage"])>0) source="InstantAmperage"
        else source="Amperage"
    }
    if (source!="InstantAmperage" && source!="Amperage") exit 3
    ma=current(values[source])
    w=v*ma/1000000
    if (w<0.05 || w>240) exit 3
    printf "%s,%d,%d,%.6f\n",source,v,ma,w
}
