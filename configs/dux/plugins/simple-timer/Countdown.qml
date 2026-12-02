pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick

QtObject {
    id: root

    readonly property int maximumSeconds: 24 * 60 * 60
    readonly property var durationPattern: /^([0-9]+)(?::([0-5][0-9]))?$/
    readonly property string status: _status
    readonly property string inputValue: _inputValue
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
    property string _inputValue: ""
    property real _remainingMs: 0
    property real _deadline: 0

    function _durationSeconds(value: string): real {
        const parts = durationPattern.exec(value);
        if (!parts)
            return 0;
        const seconds = Number(parts[1]) * 60 + Number(parts[2] ?? 0);
        return seconds <= maximumSeconds ? seconds : 0;
    }

    function acceptsDuration(value: string): bool {
        return _durationSeconds(value) > 0;
    }

    function start(value: string): void {
        const seconds = _durationSeconds(value);
        if (status !== "idle" || seconds === 0)
            return;
        _remainingMs = seconds * 1000;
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

        _remainingMs = Math.max(0, Math.min(maximumSeconds * 1000, _remainingMs + seconds * 1000));
        if (_remainingMs === 0) {
            _status = "finished";
        } else if (status === "running") {
            _deadline = now + _remainingMs;
        }
    }

    function restart(): void {
        if (status === "idle")
            return;
        if (status === "running")
            _update(Date.now());
        const seconds = remainingSeconds;
        _inputValue = `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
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
