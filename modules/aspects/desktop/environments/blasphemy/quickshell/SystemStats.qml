pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // Fractions from 0 to 1
    readonly property real cpu: cpuHistory[cpuHistory.length - 1] ?? 0
    readonly property real memory: memoryHistory[memoryHistory.length - 1] ?? 0
    // In degrees Celsius, or 0 without a sensor
    readonly property real temperature: temperatureHistory[temperatureHistory.length - 1] ?? 0
    readonly property bool hasTemperature: sensor !== ""
    // Short bursts near the limit are normal, so this needs 10 seconds of it
    readonly property bool overheating: temperatureHistory.length >= 5 && temperatureHistory.slice(-5).every(degrees => degrees > 95)

    property real memoryUsed: 0
    property real memoryTotal: 0

    // Bytes per second
    readonly property real download: downloadHistory[downloadHistory.length - 1] ?? 0
    readonly property real upload: uploadHistory[uploadHistory.length - 1] ?? 0
    // Watts going into or out of the battery
    readonly property real power: powerHistory[powerHistory.length - 1] ?? 0
    readonly property bool hasBattery: battery !== ""
    // As the kernel puts it, such as "Charging"
    property string powerStatus: ""

    // Oldest first. Two minutes in total.
    readonly property int samples: 60
    property var cpuHistory: []
    property var memoryHistory: []
    property var temperatureHistory: []
    property var downloadHistory: []
    property var uploadHistory: []
    property var powerHistory: []

    property string sensor: ""
    property string battery: ""
    property var lastCpu: null
    property var lastNetwork: null

    function remember(history, value: real): var {
        return [...history, value].slice(-samples);
    }

    // The kernel counts time spent since boot, so usage is the change between two readings
    function readCpu(text: string) {
        const times = text.split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
        const total = times.reduce((sum, time) => sum + time, 0);
        const idle = times[3] + times[4];
        if (lastCpu && total > lastCpu.total)
            cpuHistory = remember(cpuHistory, 1 - (idle - lastCpu.idle) / (total - lastCpu.total));
        lastCpu = { total, idle };
    }

    function readMemory(text: string) {
        const bytes = name => Number(text.match(new RegExp("^" + name + ":\\s+(\\d+)", "m"))?.[1]) * 1024;
        memoryTotal = bytes("MemTotal");
        memoryUsed = memoryTotal - bytes("MemAvailable");
        memoryHistory = remember(memoryHistory, memoryUsed / memoryTotal);
    }

    function readNetwork(text: string) {
        let received = 0, sent = 0;
        for (const line of text.split("\n")) {
            // Real network hardware only. VPN traffic goes through it as well,
            // so counting that too would double it.
            const match = line.match(/^\s*(?:en|eth|wl|ww|usb)\w*:\s*(.*)/);
            if (!match) continue;
            const numbers = match[1].split(/\s+/).map(Number);
            received += numbers[0];
            sent += numbers[8];
        }
        const time = Date.now();
        if (lastNetwork && time > lastNetwork.time) {
            const seconds = (time - lastNetwork.time) / 1000;
            // Totals go down when an adapter is unplugged
            downloadHistory = remember(downloadHistory, Math.max(0, received - lastNetwork.received) / seconds);
            uploadHistory = remember(uploadHistory, Math.max(0, sent - lastNetwork.sent) / seconds);
        }
        lastNetwork = { received, sent, time };
    }

    function readBattery(text: string) {
        const read = name => text.match(new RegExp("^POWER_SUPPLY_" + name + "=(.*)$", "m"))?.[1];
        powerStatus = read("STATUS") ?? "";
        // In millionths. Batteries report either power, or current and voltage.
        const watts = read("POWER_NOW")
            ? read("POWER_NOW") / 1e6
            : (read("CURRENT_NOW") / 1e6) * (read("VOLTAGE_NOW") / 1e6);
        if (isFinite(watts)) powerHistory = remember(powerHistory, Math.abs(watts));
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: {
            cpuFile.reload();
            memoryFile.reload();
            networkFile.reload();
            if (root.hasTemperature) temperatureFile.reload();
            if (root.hasBattery) batteryFile.reload();
        }
    }

    FileView {
        id: cpuFile
        path: "/proc/stat"
        onLoaded: root.readCpu(text())
    }

    FileView {
        id: memoryFile
        path: "/proc/meminfo"
        onLoaded: root.readMemory(text())
    }

    FileView {
        id: temperatureFile
        path: root.sensor
        onLoaded: root.temperatureHistory = root.remember(root.temperatureHistory, Number(text()) / 1000)
    }

    FileView {
        id: networkFile
        path: "/proc/net/dev"
        onLoaded: root.readNetwork(text())
    }

    FileView {
        id: batteryFile
        path: root.battery && root.battery + "/uevent"
        onLoaded: root.readBattery(text())
    }

    Process {
        running: true
        command: ["sh", "-c", "ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1"]
        stdout: StdioCollector {
            onStreamFinished: root.battery = text.trim()
        }
    }

    // Sensors are numbered differently from boot to boot, so find the
    // processor's by name: coretemp for Intel, k10temp for AMD
    Process {
        running: true
        command: ["sh", "-c", "grep -lE '^(coretemp|k10temp)$' /sys/class/hwmon/*/name | head -n 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const name = text.trim();
                if (name) root.sensor = name.replace(/name$/, "temp1_input");
            }
        }
    }
}
