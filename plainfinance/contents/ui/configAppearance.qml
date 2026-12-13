import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property alias cfg_cardOpacity: opacitySpin.value
    property string cfg_fontFamily: "Monospace"
    property alias cfg_fontSize: sizeSpin.value
    property string cfg_colorMain: "#FFFFFF"
    property string cfg_colorSecondary: "#9CA3AF"
    property string cfg_colorBar: "#8FB6E0"
    property string cfg_colorUp: "#98C379"
    property string cfg_colorDown: "#E05561"

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: opacitySpin
            Kirigami.FormData.label: "Card Background Opacity (%):"
            from: 0
            to: 100
            stepSize: 5
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: fontCombo
            Kirigami.FormData.label: "Font:"
            editable: true
            model: Qt.fontFamilies()
            Layout.fillWidth: true

            Component.onCompleted: {
                let idx = find(page.cfg_fontFamily)
                if (idx >= 0) currentIndex = idx
                else editText = page.cfg_fontFamily
            }
            onActivated: page.cfg_fontFamily = currentText
            onEditTextChanged: {
                if (activeFocus) page.cfg_fontFamily = editText
            }
        }

        QQC2.SpinBox {
            id: sizeSpin
            Kirigami.FormData.label: "Font Size (pt):"
            from: 7
            to: 24
        }

        Item { Kirigami.FormData.isSection: true }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Main (Ticker & Price):"
            color: page.cfg_colorMain
            onColorChanged: page.cfg_colorMain = color.toString()
        }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Secondary (Name, L/H):"
            color: page.cfg_colorSecondary
            onColorChanged: page.cfg_colorSecondary = color.toString()
        }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Range Bar:"
            color: page.cfg_colorBar
            onColorChanged: page.cfg_colorBar = color.toString()
        }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Positive (+):"
            color: page.cfg_colorUp
            onColorChanged: page.cfg_colorUp = color.toString()
        }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Negative (-):"
            color: page.cfg_colorDown
            onColorChanged: page.cfg_colorDown = color.toString()
        }
    }
}