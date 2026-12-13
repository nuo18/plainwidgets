import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property bool isRunning: false
    property int sessionSeconds: 0
    property var now: new Date()

    readonly property string monoFont: Plasmoid.configuration.fontFamily
    readonly property int fontSizePt: Plasmoid.configuration.fontSize
    readonly property color textColor: Plasmoid.configuration.colorFg
    readonly property color accentColor: Plasmoid.configuration.colorAccent
    readonly property color mutedColor: Plasmoid.configuration.colorDim
    readonly property int barLength: 30

    function pad(num) {
        return num < 10 ? "0" + num : "" + num
    }

    function makeBar(ratio, fillChar) {
        let clamped = Math.max(0, Math.min(1, ratio))
        let filled = Math.round(clamped * barLength)
        return fillChar.repeat(filled) + ".".repeat(barLength - filled)
    }

    function getDeadlineData() {
        let start = new Date(Plasmoid.configuration.startDate)
        let target = new Date(Plasmoid.configuration.targetDate)
        let diffMs = Math.max(0, target - now)
        let totalMs = Math.max(1, target - start)

        let rem = Math.floor(diffMs / 1000)
        let parts = []

        if (Plasmoid.configuration.showYears) {
            let y = Math.floor(rem / (365 * 86400))
            rem %= (365 * 86400)
            parts.push(pad(y) + "y")
        }
        if (Plasmoid.configuration.showMonths) {
            let mo = Math.floor(rem / (30 * 86400))
            rem %= (30 * 86400)
            parts.push(pad(mo) + "mo")
        }
        if (Plasmoid.configuration.showWeeks) {
            let w = Math.floor(rem / (7 * 86400))
            rem %= (7 * 86400)
            parts.push(pad(w) + "w")
        }
        if (Plasmoid.configuration.showDays) {
            let d = Math.floor(rem / 86400)
            rem %= 86400
            parts.push(pad(d) + "d")
        }
        if (Plasmoid.configuration.showHours) {
            let h = Math.floor(rem / 3600)
            rem %= 3600
            parts.push(pad(h) + "h")
        }
        if (Plasmoid.configuration.showMins) {
            let m = Math.floor(rem / 60)
            parts.push(pad(m) + "m")
        }

        let daysLeft = Math.max(1, diffMs / (1000 * 86400))
        let hoursRemaining = Math.max(0, Plasmoid.configuration.targetHours - Plasmoid.configuration.loggedHours)
        let pace = (hoursRemaining / daysLeft).toFixed(1)

        return {
            text: parts.length > 0 ? parts.join(" ") : "00m",
            ratio: diffMs / totalMs,
            pace: pace
        }
    }

    function formatSession(sec) {
        let h = Math.floor(sec / 3600)
        let m = Math.floor((sec % 3600) / 60)
        let s = sec % 60
        return pad(h) + ":" + pad(m) + ":" + pad(s)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.now = new Date()
            if (root.isRunning) {
                root.sessionSeconds += 1
            }
        }
    }

    fullRepresentation: Item {
        implicitWidth: contentCol.implicitWidth + 24
        implicitHeight: contentCol.implicitHeight + 24

        ColumnLayout {
            id: contentCol
            anchors.centerIn: parent
            spacing: 4

            property var dl: root.getDeadlineData()
            property real progressRatio: Plasmoid.configuration.loggedHours / Math.max(1, Plasmoid.configuration.targetHours)

            /*Text {
                text: "-".repeat(66)
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.mutedColor
            }*/

            Text {
                text: "GOAL: " + Plasmoid.configuration.goalName
                font.family: root.monoFont; font.pointSize: root.fontSizePt; font.bold: true; color: root.textColor
            }

            Text {
                text: "DEADLINE " + root.makeBar(contentCol.dl.ratio, "\\") + " " + contentCol.dl.text
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.accentColor
            }

            Text {
                text: "Target: " + Plasmoid.configuration.targetDate.replace("T", " ").slice(0, 16) + " | Pace needed: " + contentCol.dl.pace + "h/day"
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.textColor
            }

            Text {
                text: "-".repeat(66)
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.mutedColor
            }

            Text {
                text: "PROGRESS " + root.makeBar(contentCol.progressRatio, "/") + " " +
                      Plasmoid.configuration.loggedHours.toFixed(1) + " / " +
                      Plasmoid.configuration.targetHours.toFixed(0) + " hrs (" +
                      (contentCol.progressRatio * 100).toFixed(1) + "%)"
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.accentColor
            }

            RowLayout {
                spacing: 10

                Text {
                    text: "Session #" + Plasmoid.configuration.sessionCount + ": " + root.formatSession(root.sessionSeconds) + " |"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.textColor
                }

                Text {
                    text: root.isRunning ? "[⏸ PAUSE]" : "[▶ START]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; font.bold: true
                    color: startArea.containsMouse ? "#FFFFFF" : root.accentColor

                    MouseArea {
                        id: startArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.isRunning = !root.isRunning
                    }
                }

                Text {
                    visible: root.sessionSeconds > 0
                    text: "[■ LOG]"
                    font.family: root.monoFont; font.pointSize: root.fontSizePt; font.bold: true
                    color: logArea.containsMouse ? "#FFFFFF" : root.textColor

                    MouseArea {
                        id: logArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.isRunning = false
                            Plasmoid.configuration.loggedHours += (root.sessionSeconds / 3600.0)
                            Plasmoid.configuration.sessionCount += 1
                            root.sessionSeconds = 0
                        }
                    }
                }
            }

            Text {
                text: "-".repeat(66)
                font.family: root.monoFont; font.pointSize: root.fontSizePt; color: root.mutedColor
            }
        }
    }
}