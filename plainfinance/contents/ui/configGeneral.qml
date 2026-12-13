import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_apiKey: apiKeyField.text
    property alias cfg_ticker: tickerField.text
    property alias cfg_companyName: companyField.text
    property string cfg_currency: "USD"
    property alias cfg_refreshInterval: refreshSpin.value

    readonly property var currencyCodes: ["USD", "GBP", "EUR", "CAD", "AUD", "JPY", "INR"]
    readonly property var currencyLabels: [
        "USD ($)", "GBP (£)", "EUR (€)", "CAD (C$)", "AUD (A$)", "JPY (¥)", "INR (₹)"
    ]

    Kirigami.FormLayout {
        QQC2.TextField {
            id: apiKeyField
            Kirigami.FormData.label: "Finnhub API Key:"
            echoMode: TextInput.Password
            placeholderText: "Paste free key from finnhub.io"
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: tickerField
            Kirigami.FormData.label: "Ticker Symbol:"
            placeholderText: "AMZN"
        }

        QQC2.TextField {
            id: companyField
            Kirigami.FormData.label: "Company Name (Optional):"
            placeholderText: "Leave blank to auto-detect"
            Layout.fillWidth: true
        }

        QQC2.ComboBox {
            id: currencyCombo
            Kirigami.FormData.label: "Display Currency:"
            model: page.currencyLabels
            currentIndex: Math.max(0, page.currencyCodes.indexOf(page.cfg_currency))
            onActivated: page.cfg_currency = page.currencyCodes[currentIndex]
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.SpinBox {
            id: refreshSpin
            Kirigami.FormData.label: "Refresh Interval (sec):"
            from: 15
            to: 3600
            stepSize: 15
            editable: true
        }
    }
}