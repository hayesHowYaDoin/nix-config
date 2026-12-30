import QtQuick

IslandView {
    id: root

    // Turns values without a natural limit into fractions of the highest one.
    // The minimum keeps small amounts looking small.
    function scale(values, minimum: real): var {
        const highest = Math.max(minimum, ...values);
        return values.map(value => value / highest);
    }

    function formatSpeed(bytes: real): string {
        if (bytes >= 1e6) return (bytes / 1e6).toFixed(1) + " MB/s";
        return Math.round(bytes / 1e3) + " KB/s";
    }

    implicitWidth: rows.implicitWidth + 36
    implicitHeight: rows.implicitHeight + 28

    Binding {
        when: root.current
        target: RunningApps
        property: "active"
        value: true
    }

    Column {
        id: rows

        anchors.centerIn: parent
        spacing: 4

        MetricRow {
            icon: "\u{f061a}"
            title: "Processor"
            value: Math.round(SystemStats.cpu * 100) + "%"
            history: SystemStats.cpuHistory
        }

        MetricRow {
            readonly property real gigabyte: 1024 * 1024 * 1024

            icon: "\u{f035b}"
            title: "Memory"
            detail: (SystemStats.memoryUsed / gigabyte).toFixed(1) + " of " + Math.round(SystemStats.memoryTotal / gigabyte) + " GB"
            value: Math.round(SystemStats.memory * 100) + "%"
            history: SystemStats.memoryHistory
            alarming: SystemStats.memory > 0.9
        }

        MetricRow {
            visible: SystemStats.hasTemperature
            icon: "\u{f050f}"
            title: "Temperature"
            value: Math.round(SystemStats.temperature) + "°"
            // Drawn from 20° to 100°, where the processor starts protecting itself
            history: SystemStats.temperatureHistory.map(degrees => (degrees - 20) / 80)
            alarming: SystemStats.overheating
        }

        MetricRow {
            icon: "\u{f06f3}"
            title: "Network"
            detail: root.formatSpeed(SystemStats.upload) + " up"
            value: root.formatSpeed(SystemStats.download)
            history: root.scale(SystemStats.downloadHistory, 100e3)
        }

        MetricRow {
            visible: SystemStats.hasBattery
            icon: "\u{f0079}"
            title: "Power"
            detail: SystemStats.powerStatus
            value: SystemStats.power.toFixed(1) + " W"
            history: root.scale(SystemStats.powerHistory, 10)
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.surface
        }

        AppUsageList {
            width: parent.width
        }
    }
}
