import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import QtMultimedia
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_preset1: preset1Spin.value
    property alias cfg_preset2: preset2Spin.value
    property alias cfg_preset3: preset3Spin.value
    property alias cfg_notifyMessage: notifyField.text
    property alias cfg_playSound: soundCheck.checked
    property alias cfg_soundFile: soundField.text

    MediaPlayer {
        id: previewPlayer
        audioOutput: AudioOutput {}
        source: page.cfg_soundFile.startsWith("file://")
                ? page.cfg_soundFile
                : "file://" + page.cfg_soundFile
    }

    FileDialog {
        id: soundDialog
        title: "Choose Timer Sound"
        nameFilters: ["Audio files (*.oga *.ogg *.wav *.mp3 *.flac)", "All files (*)"]
        onAccepted: {
            // Strip "file://" so the text field stays clean
            page.cfg_soundFile = selectedFile.toString().replace("file://", "")
        }
    }

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: preset1Spin
            Kirigami.FormData.label: "Preset 1 (minutes):"
            from: 1; to: 1440; editable: true
        }

        QQC2.SpinBox {
            id: preset2Spin
            Kirigami.FormData.label: "Preset 2 (minutes):"
            from: 1; to: 1440; editable: true
        }

        QQC2.SpinBox {
            id: preset3Spin
            Kirigami.FormData.label: "Preset 3 (minutes):"
            from: 1; to: 1440; editable: true
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.TextField {
            id: notifyField
            Kirigami.FormData.label: "Notification Text:"
            Layout.fillWidth: true
        }

        QQC2.CheckBox {
            id: soundCheck
            Kirigami.FormData.label: "Alarm Sound:"
            text: "Play sound when timer finishes"
        }

        RowLayout {
            Kirigami.FormData.label: "Sound File:"
            enabled: soundCheck.checked
            Layout.fillWidth: true

            QQC2.TextField {
                id: soundField
                Layout.fillWidth: true
                placeholderText: "/usr/share/sounds/ocean/stereo/alarm-clock-elapsed.oga"
            }

            QQC2.Button {
                text: "Browse..."
                icon.name: "document-open"
                onClicked: soundDialog.open()
            }

            QQC2.Button {
                text: "Test"
                icon.name: "media-playback-start"
                onClicked: {
                    previewPlayer.stop()
                    previewPlayer.play()
                }
            }
        }
    }
}