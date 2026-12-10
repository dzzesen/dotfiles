pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins
import qs.Widgets
import "." as Local

PluginComponent {
    id: root

    readonly property bool idle: Local.Countdown.status === "idle"
    readonly property bool paused: Local.Countdown.status === "paused"
    readonly property bool finished: Local.Countdown.status === "finished"
    readonly property color statusColor: finished ? Theme.error : Theme.surfaceText

    horizontalBarPill: Component {
        Row {
            id: pill

            spacing: Theme.spacingS

            DIcon {
                anchors.verticalCenter: pill.verticalCenter
                name: root.paused ? "pause" : "timer"
                size: root.iconSize
                color: root.statusColor

                MouseArea {
                    anchors.fill: parent
                    enabled: !root.idle && !root.finished
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Local.Countdown.togglePause()
                }
            }

            StyledText {
                anchors.verticalCenter: pill.verticalCenter
                visible: !root.idle
                text: Local.Countdown.label
                color: root.statusColor
                font.pixelSize: root.textSize
                isMonospace: !root.finished
            }
        }
    }

    popoutWidth: 320
    popoutContent: Component {
        PopoutComponent {
            id: popup

            headerText: "Timer"

            Loader {
                width: popup.width
                sourceComponent: root.idle ? setupControls : countdownControls
            }
        }
    }

    Component {
        id: setupControls

        RowLayout {
            spacing: Theme.spacingS

            DTextField {
                id: durationInput

                Layout.fillWidth: true
                placeholderText: "Minutes or M:SS"
                hidePlaceholderOnFocus: false
                text: Local.Countdown.inputValue
                validator: RegularExpressionValidator {
                    regularExpression: Local.Countdown.durationPattern
                }

                Component.onCompleted: Qt.callLater(durationInput.forceActiveFocus)
                onAccepted: Local.Countdown.start(text)
            }

            DButton {
                text: "Start"
                enabled: Local.Countdown.acceptsDuration(durationInput.text)
                onClicked: Local.Countdown.start(durationInput.text)
            }
        }
    }

    Component {
        id: countdownControls

        ColumnLayout {
            spacing: Theme.spacingS

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Local.Countdown.label
                color: root.statusColor
                font.pixelSize: Theme.fontSizeLarge
                isMonospace: !root.finished
            }

            GridLayout {
                Layout.fillWidth: true
                visible: !root.finished
                columns: 3
                uniformCellWidths: true
                columnSpacing: Theme.spacingS
                rowSpacing: Theme.spacingS

                AdjustmentButton {
                    text: "−30s"
                    seconds: -30
                }

                AdjustmentButton {
                    text: "−5m"
                    seconds: -300
                }

                DButton {
                    Layout.fillWidth: true
                    text: root.paused ? "Resume" : "Pause"
                    onClicked: Local.Countdown.togglePause()
                }

                AdjustmentButton {
                    text: "+30s"
                    seconds: 30
                }

                AdjustmentButton {
                    text: "+5m"
                    seconds: 300
                }

                DButton {
                    Layout.fillWidth: true
                    text: "Restart"
                    variant: "tonal"
                    onClicked: Local.Countdown.restart()
                }
            }

            DButton {
                Layout.alignment: Qt.AlignHCenter
                visible: root.finished
                text: "Restart"
                onClicked: Local.Countdown.restart()
            }
        }
    }

    component AdjustmentButton: DButton {
        required property int seconds

        Layout.fillWidth: true
        variant: "tonal"
        onClicked: Local.Countdown.adjust(seconds)
    }
}
