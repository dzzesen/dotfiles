pragma ComponentBehavior: Bound

import QtQuick
import QtTest
import "../configs/dux/plugins/simple-timer" as TimerPlugin

TestCase {
    name: "SimpleTimer"

    readonly property QtObject countdown: TimerPlugin.Countdown

    TextInput {
        id: durationInput

        validator: RegularExpressionValidator {
            regularExpression: TimerPlugin.Countdown.durationPattern
        }
    }

    function init(): void {
        countdown.restart();
    }

    function test_onlyValidDurationsStart(): void {
        for (const invalid of ["", "0", "0:00", "-1", "1.5", "5m", "2:7", "2:60", "1441", "1440:01"]) {
            verify(!countdown.acceptsDuration(invalid));
            countdown.start(invalid);
            compare(countdown.status, "idle");
        }
        verify(countdown.acceptsDuration("0:01"));
        verify(countdown.acceptsDuration("1440:00"));
        countdown.start("1440");
        compare(countdown.status, "running");
        countdown.adjust(60);
        compare(countdown.label, "24:00:00");
    }

    function test_pauseAdjustResume(): void {
        countdown.start("5");
        countdown.togglePause();
        compare(countdown.status, "paused");
        compare(countdown.label, "5:00");

        countdown.adjust(-30);
        compare(countdown.label, "4:30");
        countdown.adjust(300);
        compare(countdown.label, "9:30");
        countdown.adjust(30);
        compare(countdown.label, "10:00");
        countdown.adjust(-300);
        compare(countdown.label, "5:00");

        wait(1100);
        compare(countdown.label, "5:00");
        countdown.togglePause();
        compare(countdown.status, "running");
        tryCompare(countdown, "remainingSeconds", 299, 1800);
    }

    function test_restartPrefillsRunningRemainingTime(): void {
        countdown.start("3");
        countdown.adjust(30);
        countdown.restart();
        compare(countdown.status, "idle");
        compare(countdown.remainingSeconds, 0);
        compare(countdown.inputValue, "3:30");
    }

    function test_restartPrefillsPausedRemainingTime(): void {
        countdown.start("3");
        countdown.togglePause();
        countdown.adjust(-10);
        countdown.restart();
        compare(countdown.status, "idle");
        compare(countdown.inputValue, "2:50");
        countdown.start(countdown.inputValue);
        compare(countdown.status, "running");
        compare(countdown.remainingSeconds, 170);
    }

    function test_subtractionClampsToZero(): void {
        countdown.start("1");
        countdown.togglePause();
        countdown.adjust(-300);
        compare(countdown.remainingSeconds, 0);
        compare(countdown.label, "Finished");
        countdown.adjust(300);
        countdown.togglePause();
        compare(countdown.status, "finished");
        compare(countdown.remainingSeconds, 0);
    }

    function test_durationFieldAcceptsMinutesAndSeconds(): void {
        durationInput.text = "12";
        verify(durationInput.acceptableInput);
        durationInput.text = "2:50";
        verify(durationInput.acceptableInput);
        durationInput.text = "2:5";
        verify(!durationInput.acceptableInput);
    }

    function test_finishesAtDeadline(): void {
        countdown.start("1");
        countdown.adjust(-59);
        tryCompare(countdown, "status", "finished", 1800);
        compare(countdown.label, "Finished");
        countdown.restart();
        compare(countdown.status, "idle");
        compare(countdown.inputValue, "0:00");
        verify(!countdown.acceptsDuration(countdown.inputValue));
    }
}
