import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.notification
import QtMultimedia

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    // Timer state
    property bool isRunning: false
    property int totalSeconds: Plasmoid.configuration.preset3 * 60
    property int remainingSeconds: Plasmoid.configuration.preset3 * 60

    // Styling
    readonly property string monoFont: Plasmoid.configuration.fontFamily
    readonly property int fontSizePt: Plasmoid.configuration.fontSize
    readonly property color textColor: Plasmoid.configuration.colorFg
    readonly property color accentColor: Plasmoid.configuration.colorAccent
    readonly property color mutedColor: Plasmoid.configuration.colorDim
    readonly property int barLength: 30

    function pad(num) {
        return num < 10 ? "0" + num : "" + num
    }

    function formatTime(sec) {
        let h = Math.floor(sec / 3600)
        let m = Math.floor((sec % 3600) / 60)
        let s = sec % 60
        return h > 0 ? (pad(h) + ":" + pad(m) + ":" + pad(s)) : (pad(m) + ":" + pad(s))
    }

    function makeBar(ratio) {
        let clamped = Math.max(0, Math.min(1, ratio))
        let filled = Math.round(clamped * barLength)
        return "\\".repeat(filled) + ".".repeat(barLength - filled)
    }

    function selectPreset(minutes) {
        root.isRunning = false
        root.totalSeconds = minutes * 60
        root.remainingSeconds = minutes * 60
    }

    // Native KDE desktop notification
    Notification {
        id: doneNotification
        componentName: "plasma_workspace"
        eventId: "notification"
        title: "Plaintimer"
        text: Plasmoid.configuration.notifyMessage
        iconName: "chronometer"
    }

    Timer {
        interval: 1000
        running: root.isRunning
        repeat: true
        onTriggered: {
            if (root.remainingSeconds > 0) {
                root.remainingSeconds -= 1
            }
            if (root.remainingSeconds === 0) {
                root.isRunning = false
                doneNotification.sendEvent()
                if (Plasmoid.configuration.playSound) {
                    alarmPlayer.stop()
                    alarmPlayer.play()
                }
            }
        }
    }

    MediaPlayer {
        id: alarmPlayer
        audioOutput: AudioOutput {
            volume: 1.0
        }
        source: Plasmoid.configuration.soundFile.startsWith("file://")
                ? Plasmoid.configuration.soundFile
                : "file://" + Plasmoid.configuration.soundFile
    }

    fullRepresentation: Item {
        implicitWidth: contentCol.implicitWidth + 24
        implicitHeight: contentCol.implicitHeight + 24

        ColumnLayout {
            id: contentCol
            anchors.centerIn: parent
            spacing: 4

            property real timeRatio: root.remainingSeconds / Math.max(1, root.totalSeconds)

            // Top divider
            Text {
                visible: Plasmoid.configuration.showDividers
                text: "-".repeat(54)
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.mutedColor
            }

            // Line 1: Depleting bar + time (Accent / Red)
            Text {
                text: "TIMER " + root.makeBar(contentCol.timeRatio) + " " +
                      root.formatTime(root.remainingSeconds) + " / " +
                      root.formatTime(root.totalSeconds)
                font.family: root.monoFont
                font.pointSize: root.fontSizePt
                color: root.accentColor
            }

            // Line 2: Presets (Light grey) + Controls (Accent / Red)
            RowLayout {
                spacing: 8

                Text {
                    text: "Presets:"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.textColor
                }

                // Preset 1
                Text {
                    text: "[" + Plasmoid.configuration.preset1 + "m]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt
                    font.bold: root.totalSeconds === Plasmoid.configuration.preset1 * 60
                    color: p1Area.containsMouse ? "#FFFFFF" : root.textColor
                    MouseArea {
                        id: p1Area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectPreset(Plasmoid.configuration.preset1)
                    }
                }

                // Preset 2
                Text {
                    text: "[" + Plasmoid.configuration.preset2 + "m]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt
                    font.bold: root.totalSeconds === Plasmoid.configuration.preset2 * 60
                    color: p2Area.containsMouse ? "#FFFFFF" : root.textColor
                    MouseArea {
                        id: p2Area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectPreset(Plasmoid.configuration.preset2)
                    }
                }

                // Preset 3
                Text {
                    text: "[" + Plasmoid.configuration.preset3 + "m]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt
                    font.bold: root.totalSeconds === Plasmoid.configuration.preset3 * 60
                    color: p3Area.containsMouse ? "#FFFFFF" : root.textColor
                    MouseArea {
                        id: p3Area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectPreset(Plasmoid.configuration.preset3)
                    }
                }

                Text {
                    text: "|"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.mutedColor
                }

                // START / PAUSE Button (Accent / Red)
                Text {
                    text: root.isRunning ? "[⏸ PAUSE]" : "[▶ START]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; font.bold: true
                    color: startArea.containsMouse ? "#FFFFFF" : root.accentColor
                    MouseArea {
                        id: startArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.remainingSeconds === 0) {
                                root.remainingSeconds = root.totalSeconds
                            }
                            root.isRunning = !root.isRunning
                        }
                    }
                }

                // RESET Button (Accent / Red)
                Text {
                    text: "[↺ RESET]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; font.bold: true
                    color: resetArea.containsMouse ? "#FFFFFF" : root.accentColor
                    MouseArea {
                        id: resetArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.isRunning = false
                            root.remainingSeconds = root.totalSeconds
                        }
                    }
                }
            }

            // Bottom divider
            Text {
                visible: Plasmoid.configuration.showDividers
                text: "-".repeat(54)
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.mutedColor
            }
        }
    }
}
