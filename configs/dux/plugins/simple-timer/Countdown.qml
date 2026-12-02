pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick

QtObject {
    id: root

    readonly property int maximumMinutes: 1440
    readonly property string status: _status
    readonly property string lastMinutes: _lastMinutes
    readonly property int remainingSeconds: Math.ceil(_remainingMs / 1000)
    readonly property string label: {
        if (status === "finished")
            return "Finished";
        const hours = Math.floor(remainingSeconds / 3600);
        const minutes = Math.floor((remainingSeconds % 3600) / 60);
        const seconds = String(remainingSeconds % 60).padStart(2, "0");
        return hours > 0 ? `${hours}:${String(minutes).padStart(2, "0")}:${seconds}` : `${minutes}:${seconds}`;
    }

    property string _status: "idle"
    property string _lastMinutes: ""
    property real _remainingMs: 0
    property real _deadline: 0

    function acceptsMinutes(value: string): bool {
        return /^[0-9]+$/.test(value) && Number(value) >= 1 && Number(value) <= maximumMinutes;
    }

    function start(value: string): void {
        if (status !== "idle" || !acceptsMinutes(value))
            return;
        _lastMinutes = value;
        _remainingMs = Number(value) * 60000;
        _deadline = Date.now() + _remainingMs;
        _status = "running";
    }

    function togglePause(): void {
        const now = Date.now();
        if (status === "running") {
            _update(now);
            if (status === "running")
                _status = "paused";
        } else if (status === "paused") {
            _deadline = now + _remainingMs;
            _status = "running";
        }
    }

    function adjust(seconds: int): void {
        const now = Date.now();
        if (status === "running")
            _update(now);
        if (status !== "running" && status !== "paused")
            return;

        _remainingMs = Math.max(0, _remainingMs + seconds * 1000);
        if (_remainingMs === 0) {
            _status = "finished";
        } else if (status === "running") {
            _deadline = now + _remainingMs;
        }
    }

    function reset(): void {
        _remainingMs = 0;
        _deadline = 0;
        _status = "idle";
    }

    function _update(now: real): void {
        _remainingMs = Math.max(0, _deadline - now);
        if (_remainingMs === 0)
            _status = "finished";
    }

    property Timer _ticker: Timer {
        interval: 100
        repeat: true
        running: root.status === "running"
        onTriggered: root._update(Date.now())
    }
}
