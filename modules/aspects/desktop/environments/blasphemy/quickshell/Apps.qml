pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

// Finds and starts installed applications
Singleton {
    id: root

    readonly property list<string> terminal: ["ghostty", "-e"]

    // The best matches, or the most used apps when there's nothing to match
    function search(query: string): var {
        const wanted = query.trim().toLowerCase();
        return DesktopEntries.applications.values
            .map(app => ({ app, score: match(app, wanted), usage: usage(app) }))
            .filter(result => result.score > 0)
            // Usage settles close calls, without burying a clearly better match
            .sort((a, b) => (b.score + Math.min(15, b.usage)) - (a.score + Math.min(15, a.usage))
                || b.usage - a.usage
                || a.app.name.localeCompare(b.app.name))
            .map(result => result.app);
    }

    function match(app, wanted: string): real {
        if (wanted === "") return 1;
        const name = app.name.toLowerCase();
        if (name.startsWith(wanted)) return 100;
        if (startsWord(name, wanted)) return 85;
        if (name.includes(wanted)) return 65;
        if ([app.genericName, ...app.keywords].some(text => startsWord(text.toLowerCase(), wanted))) return 45;
        return skipsLetters(name, wanted) ? 25 : 0;
    }

    function startsWord(text: string, wanted: string): bool {
        return (" " + text.replace(/[^\p{L}\p{N}]+/gu, " ")).includes(" " + wanted);
    }

    // Whether the letters all appear in order, such as "sptfy" in "spotify"
    function skipsLetters(name: string, wanted: string): bool {
        if (wanted[0] !== name[0]) return false;
        let found = 0;
        for (const letter of name) if (letter === wanted[found]) found++;
        return found === wanted.length;
    }

    // Launches count for less as they get older, halving every two weeks
    function usage(app): real {
        const record = history.launches[app.id];
        if (!record) return 0;
        const days = (Date.now() - record.last) / 86400000;
        return record.count * Math.pow(0.5, days / 14);
    }

    function launch(app) {
        history.launches = Object.assign({}, history.launches, {
            [app.id]: { count: usage(app) + 1, last: Date.now() }
        });

        // Started by Hyprland rather than from here, because systemd stops
        // everything Quickshell started whenever Quickshell restarts
        const command = [...(app.runInTerminal ? terminal : []), ...app.command].map(quote).join(" ");
        const directory = app.workingDirectory ? "cd " + quote(app.workingDirectory) + " && " : "";
        Hyprland.dispatch("hl.dsp.exec_cmd(" + JSON.stringify(directory + command) + ")");
    }

    function quote(argument: string): string {
        return "'" + argument.replace(/'/g, "'\\''") + "'";
    }

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/blasphemy/launches.json"
        // Doesn't exist until the first launch
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: history

            property var launches: ({})
        }
    }
}
