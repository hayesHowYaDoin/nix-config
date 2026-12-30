pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    // Everything not yet dismissed, newest first
    readonly property var history: [...server.trackedNotifications.values].reverse()

    // Those waiting to be seen in the island, oldest first
    property var pending: []
    // Urgent ones stay in front until they're dealt with
    readonly property var current: pending.filter(isUrgent).pop() ?? pending[pending.length - 1] ?? null

    property bool doNotDisturb: false
    // Set while the pointer is over the notification
    property bool paused: false

    // When each one arrived, by id
    property var arrivals: ({})

    function isUrgent(notification): bool {
        return notification?.urgency === NotificationUrgency.Critical;
    }

    // Opens whatever the notification is about, if the app supports that
    function activate(notification) {
        const action = notification.actions.find(a => a.identifier === "default");
        if (action) action.invoke();
        // Invoking usually dismisses it already
        if (notification?.tracked) notification.dismiss();
    }

    function clear() {
        for (const notification of history) notification.dismiss();
    }

    // Shows a notification in the island, as the newest one
    function present(notification) {
        arrivals[notification.id] = new Date();
        if (doNotDisturb && !isUrgent(notification)) return;
        pending = [...pending.filter(n => n !== notification), notification];
        // It may have been showing already, in which case its time starts over
        schedule();
    }

    function hideCurrent() {
        const transients = pending.filter(n => n.transient && !isUrgent(n));
        pending = pending.filter(isUrgent);
        for (const notification of transients) notification.expire();
    }

    function schedule() {
        if (!current || paused || isUrgent(current)) {
            timer.stop();
            return;
        }
        // Milliseconds, despite what the Quickshell docs say
        const requested = current.expireTimeout;
        timer.interval = requested > 0 ? Math.max(2000, Math.min(15000, requested)) : 5000;
        timer.restart();
    }

    onCurrentChanged: schedule()
    onPausedChanged: schedule()
    onDoNotDisturbChanged: if (doNotDisturb) hideCurrent()

    Timer {
        id: timer
        onTriggered: root.hideCurrent()
    }

    NotificationServer {
        id: server

        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notification => {
            notification.tracked = true;
            notification.closed.connect(() => {
                root.pending = root.pending.filter(n => n !== notification);
                delete root.arrivals[notification.id];
            });

            // Apps can reuse a notification for something new, which only changes
            // its contents instead of sending another
            const updated = () => root.present(notification);
            notification.summaryChanged.connect(updated);
            notification.bodyChanged.connect(updated);
            notification.urgencyChanged.connect(updated);

            // Already seen before a reload
            if (notification.lastGeneration) return;
            root.present(notification);

            // Don't let a chatty app grow the list forever
            if (root.history.length > 50) root.history[root.history.length - 1].expire();
        }
    }
}
