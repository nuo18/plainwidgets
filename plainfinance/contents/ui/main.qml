import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    // Live stock data
    property real currentPrice: 273.67
    property real priceChange: 3.08
    property real percentChange: 1.14
    property real dayLow: 269.10
    property real dayHigh: 275.40
    property string autoCompanyName: ""
    property string stockCurrency: "USD"
    property real exchangeRate: 1.0
    property bool hasError: false

    readonly property var currencySymbols: ({
        "USD": "$", "GBP": "£", "EUR": "€",
        "CAD": "C$", "AUD": "A$", "JPY": "¥", "INR": "₹"
    })

    // Styling
    readonly property string monoFont: Plasmoid.configuration.fontFamily
    readonly property int fontSizePt: Plasmoid.configuration.fontSize
    readonly property color mainColor: Plasmoid.configuration.colorMain
    readonly property color secondaryColor: Plasmoid.configuration.colorSecondary
    readonly property color barColor: Plasmoid.configuration.colorBar
    readonly property color trendColor: priceChange >= 0
                                        ? Plasmoid.configuration.colorUp
                                        : Plasmoid.configuration.colorDown
    readonly property int barLength: 20

    readonly property string displaySymbol: currencySymbols[Plasmoid.configuration.currency] || "$"
    readonly property string displayName: {
        let custom = Plasmoid.configuration.companyName.trim()
        if (custom.length > 0) return custom
        if (autoCompanyName.length > 0) return autoCompanyName
        return Plasmoid.configuration.ticker.toUpperCase()
    }

    function makeBar() {
        let range = dayHigh - dayLow
        let ratio = range > 0 ? (currentPrice - dayLow) / range : 0.5
        let clamped = Math.max(0, Math.min(1, ratio))
        let filled = Math.round(clamped * barLength)
        return "/".repeat(filled) + ".".repeat(barLength - filled)
    }

    function formatSigned(val, suffix) {
        let sign = val >= 0 ? "+" : ""
        return sign + val.toFixed(2) + suffix
    }

    // 1. Fetch company name & native currency (called on startup / ticker change)
    function fetchProfile() {
        let key = Plasmoid.configuration.apiKey.trim()
        let sym = Plasmoid.configuration.ticker.trim().toUpperCase()
        if (!key || !sym) return

        let xhr = new XMLHttpRequest()
        xhr.open("GET", "https://finnhub.io/api/v1/stock/profile2?symbol=" + encodeURIComponent(sym) + "&token=" + encodeURIComponent(key))
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    let data = JSON.parse(xhr.responseText)
                    if (data && data.name) {
                        root.autoCompanyName = data.name
                    }
                    if (data && data.currency) {
                        root.stockCurrency = data.currency.toUpperCase()
                    } else {
                        root.stockCurrency = "USD"
                    }
                    root.fetchExchangeRate()
                } catch (e) {}
            }
        }
        xhr.send()
    }

    // 2. Fetch live FX rate via Frankfurter (no API key needed)
    function fetchExchangeRate() {
        let fromCur = root.stockCurrency || "USD"
        let toCur = Plasmoid.configuration.currency || "USD"

        if (fromCur === toCur) {
            root.exchangeRate = 1.0
            return
        }

        let xhr = new XMLHttpRequest()
        xhr.open("GET", "https://api.frankfurter.dev/v1/latest?from=" + encodeURIComponent(fromCur) + "&to=" + encodeURIComponent(toCur))
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    let data = JSON.parse(xhr.responseText)
                    if (data && data.rates && data.rates[toCur]) {
                        root.exchangeRate = data.rates[toCur]
                    }
                } catch (e) {}
            }
        }
        xhr.send()
    }

    // 3. Fetch live stock quote
    function fetchQuote() {
        let key = Plasmoid.configuration.apiKey.trim()
        let sym = Plasmoid.configuration.ticker.trim().toUpperCase()
        if (!key || !sym) return

        let xhr = new XMLHttpRequest()
        xhr.open("GET", "https://finnhub.io/api/v1/quote?symbol=" + encodeURIComponent(sym) + "&token=" + encodeURIComponent(key))
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        let data = JSON.parse(xhr.responseText)
                        if (data && data.c !== undefined && data.c !== 0) {
                            root.currentPrice = data.c
                            root.priceChange = data.d || 0
                            root.percentChange = data.dp || 0
                            root.dayLow = data.l || data.c
                            root.dayHigh = data.h || data.c
                            root.hasError = false
                        }
                    } catch (e) {
                        root.hasError = true
                    }
                } else {
                    root.hasError = true
                }
            }
        }
        xhr.send()
    }

    Component.onCompleted: {
        fetchProfile()
        fetchQuote()
        fetchExchangeRate()
    }

    Connections {
        target: Plasmoid.configuration
        function onTickerChanged() {
            root.autoCompanyName = ""
            root.fetchProfile()
            root.fetchQuote()
        }
        function onApiKeyChanged() {
            root.fetchProfile()
            root.fetchQuote()
        }
        function onCurrencyChanged() {
            root.fetchExchangeRate()
        }
    }

    // Quote refresh timer
    Timer {
        interval: Math.max(15, Plasmoid.configuration.refreshInterval) * 1000
        running: true
        repeat: true
        onTriggered: root.fetchQuote()
    }

    // Exchange rate refresh timer (every hour)
    Timer {
        interval: 3600 * 1000
        running: true
        repeat: true
        onTriggered: root.fetchExchangeRate()
    }

    fullRepresentation: Item {
        implicitWidth: 210
        implicitHeight: 190

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: Qt.rgba(0.08, 0.09, 0.11, Plasmoid.configuration.cardOpacity / 100.0)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 4

                // Line 1: Ticker (White) + Converted Change (Green/Red)
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: Plasmoid.configuration.ticker.toUpperCase()
                        font.family: root.monoFont
                        font.pointSize: root.fontSizePt + 2
                        font.bold: true
                        color: root.mainColor
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.formatSigned(root.priceChange * root.exchangeRate, "")
                        font.family: root.monoFont
                        font.pointSize: root.fontSizePt
                        color: root.trendColor
                    }
                }

                // Line 2: Auto Company Name (Light Grey) + Percent Change (Green/Red)
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: root.displayName
                        font.family: root.monoFont
                        font.pointSize: root.fontSizePt - 1
                        color: root.secondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.formatSigned(root.percentChange, "%")
                        font.family: root.monoFont
                        font.pointSize: root.fontSizePt
                        color: root.trendColor
                    }
                }

                Item { Layout.fillHeight: true }

                // Line 3: Day's Range Bar (Blueish)
                Text {
                    text: root.makeBar()
                    font.family: root.monoFont
                    font.pointSize: root.fontSizePt
                    color: root.barColor
                    Layout.alignment: Qt.AlignHCenter
                }

                // Line 4: Converted Low & High (Light Grey)
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "L:" + (root.dayLow * root.exchangeRate).toFixed(2)
                        font.family: root.monoFont
                        font.pointSize: root.fontSizePt - 1
                        color: root.secondaryColor
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "H:" + (root.dayHigh * root.exchangeRate).toFixed(2)
                        font.family: root.monoFont
                        font.pointSize: root.fontSizePt - 1
                        color: root.secondaryColor
                    }
                }

                Item { Layout.fillHeight: true }

                // Bottom Line: Converted Price (Bold White with Currency Symbol)
                Text {
                    text: root.displaySymbol + (root.currentPrice * root.exchangeRate).toFixed(2)
                    font.family: root.monoFont
                    font.pointSize: root.fontSizePt + 8
                    font.bold: true
                    color: root.mainColor
                    Layout.alignment: Qt.AlignRight
                }
            }
        }
    }
}