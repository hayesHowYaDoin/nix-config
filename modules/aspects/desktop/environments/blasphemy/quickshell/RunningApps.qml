pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// What each app is using, counting all of its processes together
Singleton {
    id: root

    // Set while the list is on screen, since reading every process takes some work
    property bool active: false
    property bool byMemory: false

    property var apps: []
    readonly property var top: [...apps].sort((a, b) => byMemory ? b.memory - a.memory : b.cpu - a.cpu)
    // The first reading has nothing to compare with
    property bool measured: false

    property var lastTimes: ({})
    property real lastTotal: 0

    readonly property int pageSize: 4096

    function read(text: string) {
        const processes = {};
        let total = 0;

        for (const line of text.split("\n")) {
            const colon = line.indexOf(":");
            const path = line.slice(0, colon).split("/");
            const content = line.slice(colon + 1);

            if (path[2] === "stat") {
                if (content.startsWith("cpu ")) total = content.trim().split(/\s+/).slice(1, 9).reduce((sum, time) => sum + Number(time), 0);
                continue;
            }

            const id = path[2];
            if (path[3] === "stat") {
                // Names can contain spaces and brackets, so look for the last one
                const end = content.lastIndexOf(")");
                const fields = content.slice(end + 2).split(" ");
                // The kernel's own threads all belong to process 2
                if (id === "2" || fields[1] === "2") continue;
                processes[id] = {
                    name: content.slice(content.indexOf("(") + 1, end),
                    time: Number(fields[11]) + Number(fields[12]),
                    memory: 0
                };
            } else if (processes[id]) {
                // Leaves out memory shared with other processes, which would be counted repeatedly
                const pages = content.split(" ").map(Number);
                processes[id].memory = (pages[1] - pages[2]) * pageSize;
            }
        }

        const elapsed = total - lastTotal;
        const grouped = {};
        const times = {};
        for (const [id, process] of Object.entries(processes)) {
            const name = tidy(process.name);
            const app = grouped[name] ?? { name, cpu: 0, memory: 0 };
            grouped[name] = app;
            app.memory += process.memory;
            if (lastTimes[id] !== undefined && elapsed > 0)
                app.cpu += Math.max(0, process.time - lastTimes[id]) / elapsed;
            times[id] = process.time;
        }

        measured = lastTotal > 0;
        lastTimes = times;
        lastTotal = total;
        apps = Object.values(grouped);
    }

    // NixOS wraps many programs, so that "brave" runs as ".brave-wrapped". The
    // kernel also cuts names off after 15 characters.
    function tidy(name: string): string {
        return name.replace(/^\./, "").replace(/-(un)?w(r(a(p(p(e(d)?)?)?)?)?)?$/, "").replace(/-$/, "");
    }

    onActiveChanged: {
        measured = false;
        lastTimes = {};
        lastTotal = 0;
        if (active) reader.running = true;
    }

    Timer {
        // Quick at first, so there's something to show straight away
        interval: root.measured ? 2000 : 500
        repeat: true
        running: root.active
        onTriggered: reader.running = true
    }

    Process {
        id: reader

        command: ["sh", "-c", "grep -s '' /proc/stat /proc/[0-9]*/stat /proc/[0-9]*/statm"]
        stdout: StdioCollector {
            onStreamFinished: if (root.active) root.read(text)
        }
    }
}
