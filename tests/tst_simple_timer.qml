pragma ComponentBehavior: Bound

import QtQuick
import QtTest
import "../configs/dux/plugins/simple-timer" as TimerPlugin

TestCase {
    name: "SimpleTimer"

    readonly property QtObject countdown: TimerPlugin.Countdown

    function init(): void {
        countdown.reset();
    }

    function test_onlyValidWholeMinutesStart(): void {
        for (const invalid of ["", "0", "-1", "1.5", "5m", "1441"]) {
            verify(!countdown.acceptsMinutes(invalid));
            countdown.start(invalid);
            compare(countdown.status, "idle");
        }
        countdown.start("1440");
        compare(countdown.status, "running");
        compare(countdown.label, "24:00:00");
    }

    function test_pauseAdjustResume(): void {
        countdown.start("5");
        countdown.togglePause();
        compare(countdown.status, "paused");
        compare(countdown.label, "5:00");

        countdown.adjust(-10);
        compare(countdown.label, "4:50");
        countdown.adjust(-60);
        compare(countdown.label, "3:50");
        countdown.adjust(10);
        compare(countdown.label, "4:00");
        countdown.adjust(60);
        compare(countdown.label, "5:00");

        wait(1100);
        compare(countdown.label, "5:00");
        countdown.togglePause();
        compare(countdown.status, "running");
        tryCompare(countdown, "remainingSeconds", 299, 1800);
    }

    function test_restartKeepsEnteredMinutes(): void {
        countdown.start("3");
        countdown.adjust(60);
        compare(countdown.label, "4:00");
        countdown.reset();
        compare(countdown.status, "idle");
        compare(countdown.remainingSeconds, 0);
        compare(countdown.lastMinutes, "3");
    }

    function test_subtractionClampsToZero(): void {
        countdown.start("1");
        countdown.togglePause();
        countdown.adjust(-60);
        compare(countdown.remainingSeconds, 0);
        compare(countdown.label, "Finished");
        countdown.adjust(10);
        countdown.togglePause();
        compare(countdown.status, "finished");
        compare(countdown.remainingSeconds, 0);
    }

    function test_finishesAtDeadline(): void {
        countdown.start("1");
        countdown.adjust(-59);
        tryCompare(countdown, "status", "finished", 1800);
        compare(countdown.label, "Finished");
        countdown.reset();
        compare(countdown.lastMinutes, "1");
    }
}
