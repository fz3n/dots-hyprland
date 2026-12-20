pragma Singleton

import QtQuick
import qs.modules.common
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

/**
 * Simple hyprsunset service with automatic mode, controlled through "hyprctl hyprsunset".
 */
Singleton {
    id: root
    signal gammaChangeAttempt()

    readonly property real gammaLowerLimit: 25

    property string from: Config.options?.light?.night?.from ?? "19:00" 
    property string to: Config.options?.light?.night?.to ?? "06:30"
    property bool automatic: Config.options?.light?.night?.automatic && (Config?.ready ?? true)
    property int colorTemperature: Config.options?.light?.night?.colorTemperature ?? 5000
    property int defaultColorTemperature: 6000
    property int gamma: 100
    property bool shouldBeOn
    property bool firstEvaluation: true
    property bool temperatureActive: false

    property int fromHour: Number(from.split(":")[0])
    property int fromMinute: Number(from.split(":")[1])
    property int toHour: Number(to.split(":")[0])
    property int toMinute: Number(to.split(":")[1])

    property int clockHour: DateTime.clock.hours
    property int clockMinute: DateTime.clock.minutes

    property var manualActive
    property int manualActiveHour
    property int manualActiveMinute

    onClockMinuteChanged: reEvaluate()
    onAutomaticChanged: {
        root.manualActive = undefined;
        root.firstEvaluation = true;
        reEvaluate();
    }

    function inBetween(t, from, to) {
        if (from < to) {
            return (t >= from && t <= to);
        } else {
            // Wrapped around midnight
            return (t >= from || t <= to);
        }
    }

    function reEvaluate() {
        const t = clockHour * 60 + clockMinute;
        const from = fromHour * 60 + fromMinute;
        const to = toHour * 60 + toMinute;
        const manualActive = manualActiveHour * 60 + manualActiveMinute;

        if (root.manualActive !== undefined && (inBetween(from, manualActive, t) || inBetween(to, manualActive, t))) {
            root.manualActive = undefined;
        }
        root.shouldBeOn = inBetween(t, from, to);
        if (firstEvaluation) {
            firstEvaluation = false;
            root.ensureState();
        }
    }

    onShouldBeOnChanged: ensureState()
    function ensureState() {
        // console.log("[Hyprsunset] Ensuring state:", root.shouldBeOn, "Automatic mode:", root.automatic);
        if (!root.automatic || root.manualActive !== undefined)
            return;
        if (root.shouldBeOn) {
            root.enableTemperature();
        } else {
            root.disableTemperature();
        }
    }

    // hyprsunset is started once and then controlled with "hyprctl hyprsunset".
    // A missing instance is restarted only when night light is turned on.
    function startHyprsunset() {
        Quickshell.execDetached(["/usr/bin/sh", "-c", "/usr/bin/pidof hyprsunset >/dev/null || exec /usr/bin/hyprsunset"]);
    }

    function hyprsunsetCtl(args) {
        Quickshell.execDetached(["/usr/bin/hyprctl", "hyprsunset", ...args]);
    }

    function load() {
        root.startHyprsunset();
        root.ensureState();
    }

    function enableTemperature() {
        root.temperatureActive = true;
        root.startHyprsunset();
        root.hyprsunsetCtl(["temperature", `${root.colorTemperature}`]);
    }

    function disableTemperature() {
        root.temperatureActive = false;
        root.hyprsunsetCtl(["temperature", `${root.defaultColorTemperature}`]);
    }

    // Scrolling and slider drags call this many times a second. The value updates
    // right away; hyprctl runs at most once per gammaThrottle interval, with the latest value.
    function setGamma(gamma) {
        root.gamma = Math.max(root.gammaLowerLimit, Math.min(100, gamma));
        root.gammaChangeAttempt();
        if (!gammaThrottle.running) {
            root.hyprsunsetCtl(["gamma", `${root.gamma}`]);
            root.sentGamma = root.gamma;
            gammaThrottle.start();
        }
    }
    property int sentGamma: 100
    Timer {
        id: gammaThrottle
        interval: 100
        onTriggered: {
            if (root.sentGamma !== root.gamma) {
                root.hyprsunsetCtl(["gamma", `${root.gamma}`]);
                root.sentGamma = root.gamma;
                gammaThrottle.start();
            }
        }
    }

    function fetchState() {
        fetchProc.running = true;
    }

    Process {
        id: fetchProc
        running: true
        command: ["/usr/bin/hyprctl", "hyprsunset", "temperature"]
        stdout: StdioCollector {
            id: stateCollector
            onStreamFinished: {
                const output = stateCollector.text.trim();
                if (output.length == 0 || output.startsWith("Couldn't"))
                    root.temperatureActive = false;
                else
                    root.temperatureActive = (output != root.defaultColorTemperature); // 6000 is the default when off
            }
        }
    }

    function toggleTemperature(active = undefined) {
        if (root.manualActive === undefined) {
            root.manualActive = root.temperatureActive;
            root.manualActiveHour = root.clockHour;
            root.manualActiveMinute = root.clockMinute;
        }

        root.manualActive = active !== undefined ? active : !root.manualActive;
        if (root.manualActive) {
            root.enableTemperature();
        } else {
            root.disableTemperature();
        }
    }

    // Change temp
    Connections {
        target: Config.options.light.night
        function onColorTemperatureChanged() {
            if (!root.temperatureActive) return;
            root.hyprsunsetCtl(["temperature", `${Config.options.light.night.colorTemperature}`]);
        }
    }
}