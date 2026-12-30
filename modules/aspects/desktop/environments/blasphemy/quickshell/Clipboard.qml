pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// The history that cliphist keeps, see cliphist.nix
Singleton {
    id: root

    readonly property list<string> cliphist: ["cliphist", "-db-path", Quickshell.env("XDG_RUNTIME_DIR") + "/cliphist.db"]

    // Newest first
    property var entries: []

    function refresh() {
        listing.running = true;
    }

    function search(query: string): var {
        const wanted = query.trim().toLowerCase();
        return entries.filter(entry => entry.text.toLowerCase().includes(wanted));
    }

    // wl-copy keeps running to hold what was copied. A scope of its own lets it
    // outlive Quickshell, because systemd stops everything in the service.
    readonly property list<string> scope: ["systemd-run", "--user", "--scope", "--quiet", "--collect"]

    function write(text: string) {
        Quickshell.execDetached([...scope, "wl-copy", "--", text]);
    }

    function copy(entry) {
        Quickshell.execDetached([...scope, "sh", "-c", 'id=$1; shift; "$@" decode "$id" | wl-copy', "sh", entry.id, ...cliphist]);
    }

    function remove(entry) {
        entries = entries.filter(other => other.id !== entry.id);
        Quickshell.execDetached(["sh", "-c", 'id=$1; shift; printf "%s\\t\\n" "$id" | "$@" delete', "sh", entry.id, ...cliphist]);
    }

    // Each line is an ID, a tab, and the start of what was copied
    function parse(line: string): var {
        const tab = line.indexOf("\t");
        const text = line.slice(tab + 1);
        const image = text.match(/^\[\[ binary data (.+) (\w+) (\d+)x(\d+) \]\]$/);
        return {
            id: line.slice(0, tab),
            text: image ? "Image, " + image[3] + " × " + image[4] : text.trim(),
            format: image ? image[2] : ""
        };
    }

    Process {
        id: listing

        command: [...root.cliphist, "-preview-width", "300", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(line => line.includes("\t")).map(root.parse)
        }
    }
}
