// Run with macOS JavaScript for Automation. Only H10 is looked up by bundle ID.
// Uses NSRunningApplication, with no keystrokes, screen capture or Apple Events.
ObjC.import('AppKit');
function run(args) {
    if (args[0] === 'power') {
        var p = $.NSProcessInfo.processInfo;
        if (p.isLowPowerModeEnabled) return 'low-power';
        if (Number(p.thermalState) >= 2) return 'thermal';
        return 'ready';
    }
    var matches = $.NSRunningApplication.runningApplicationsWithBundleIdentifier('local.h10.quiet');
    var count = Number(matches.count);
    if (count === 0) return 'absent';
    if (count !== 1) return 'multiple';
    var instance = matches.objectAtIndex(0);
    var location = ObjC.unwrap(instance.bundleURL.path);
    if (location !== args[1]) return 'other-path';
    var pid = String(instance.processIdentifier);
    if (args[0] === 'find') return pid;
    if (args[0] === 'quit' && args[2] === pid) {
        return instance.terminate ? 'requested' : 'declined';
    }
    return 'changed';
}
