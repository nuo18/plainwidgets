import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_goalName: goalNameField.text
    property alias cfg_startDate: startDateField.text
    property alias cfg_targetDate: targetDateField.text
    property double cfg_targetHours
    property double cfg_loggedHours
    property int cfg_sessionCount

    property alias cfg_showYears: yearsBox.checked
    property alias cfg_showMonths: monthsBox.checked
    property alias cfg_showWeeks: weeksBox.checked
    property alias cfg_showDays: daysBox.checked
    property alias cfg_showHours: hoursBox.checked
    property alias cfg_showMins: minsBox.checked

    property bool confirmReset: false

    Kirigami.FormLayout {
        QQC2.TextField {
            id: goalNameField
            Kirigami.FormData.label: "Goal Name:"
        }

        QQC2.TextField {
            id: startDateField
            Kirigami.FormData.label: "Start Date (ISO):"
        }

        QQC2.TextField {
            id: targetDateField
            Kirigami.FormData.label: "Target Date (ISO):"
        }

        QQC2.Label {
            text: "Format: YYYY-MM-DDTHH:MM:SS"
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            opacity: 0.7
        }

        QQC2.TextField {
            id: targetHoursField
            Kirigami.FormData.label: "Target Hours:"
            text: page.cfg_targetHours.toString()
            validator: RegularExpressionValidator { regularExpression: /^[0-9]*\.?[0-9]*$/ }
            onTextEdited: {
                let val = parseFloat(text)
                if (!isNaN(val) && val > 0) page.cfg_targetHours = val
            }
        }

        Item { Kirigami.FormData.isSection: true }

        // Countdown unit checkboxes
        GridLayout {
            Kirigami.FormData.label: "Deadline Units:"
            columns: 3
            columnSpacing: Kirigami.Units.largeSpacing

            QQC2.CheckBox { id: yearsBox; text: "Years" }
            QQC2.CheckBox { id: monthsBox; text: "Months" }
            QQC2.CheckBox { id: weeksBox; text: "Weeks" }
            QQC2.CheckBox { id: daysBox; text: "Days" }
            QQC2.CheckBox { id: hoursBox; text: "Hours" }
            QQC2.CheckBox { id: minsBox; text: "Minutes" }
        }

        Item { Kirigami.FormData.isSection: true }

        // Read-only progress + safe reset
        QQC2.Label {
            Kirigami.FormData.label: "Current Progress:"
            text: page.cfg_loggedHours.toFixed(2) + " hrs across " + page.cfg_sessionCount + " sessions"
        }

        QQC2.Button {
            text: page.confirmReset ? "Click again to confirm reset" : "Reset Progress to Zero"
            icon.name: "edit-clear-history"
            onClicked: {
                if (!page.confirmReset) {
                    page.confirmReset = true
                } else {
                    page.cfg_loggedHours = 0.0
                    page.cfg_sessionCount = 0
                    page.confirmReset = false
                }
            }
        }
    }
}