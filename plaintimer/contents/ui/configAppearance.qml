import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property alias cfg_showDividers: dividersBox.checked
    property string cfg_fontFamily: "Monospace"
    property alias cfg_fontSize: sizeSpin.value
    property string cfg_colorFg: "#C8CCD4"
    property string cfg_colorAccent: "#E05561"
    property string cfg_colorDim: "#6B7280"

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: dividersBox
            Kirigami.FormData.label: "Layout:"
            text: "Show divider lines (-----)"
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
            from: 6
            to: 36
        }

        Item { Kirigami.FormData.isSection: true }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Main (Presets):"
            color: page.cfg_colorFg
            onColorChanged: page.cfg_colorFg = color.toString()
        }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Accent (Timer & Buttons):"
            color: page.cfg_colorAccent
            onColorChanged: page.cfg_colorAccent = color.toString()
        }

        KQuickControls.ColorButton {
            Kirigami.FormData.label: "Secondary (Dividers):"
            color: page.cfg_colorDim
            onColorChanged: page.cfg_colorDim = color.toString()
        }
    }
}

