# plainwidgets

A minimalist KDE Plasma 6 widget suite.

![Plainwidgets Preview](preview.png)

## Widgets Included

* **Plaingoals** — Track a long-term goal with a depleting deadline countdown, customizable time units, required daily pace, and a built-in session timer.
* **Plaintimer** — Minimalist countdown and Pomodoro timer with 3 quick-click presets, native KDE desktop notifications, and customizable alarm sounds.
* **Plainfinance** — Compact stock ticker powered by Finnhub and Frankfurter, featuring auto-detected company names, a day's range bar, and live currency conversion.

---

## Requirements

* KDE Plasma 6
* `qt6-multimedia` / `qml6-module-qtmultimedia` *(for Plaintimer alarm sounds)*
* A free [Finnhub](https://finnhub.io/) API key *(for Plainfinance)*
* `plasma-sdk` *(optional, for testing with `plasmoidviewer`)*

---

## Installation

Clone the repository and install any widget using `kpackagetool6`:

```bash
git clone https://github.com/nuo18/plainwidgets.git
cd plainwidgets

# Install whichever widgets you want:
kpackagetool6 --type Plasma/Applet --install ./plaingoals
kpackagetool6 --type Plasma/Applet --install ./plaintimer
kpackagetool6 --type Plasma/Applet --install ./plainfinance
```

Right-click your desktop → **Enter Edit Mode** → **Add Widgets** and search for `Plain`.

---

## Development & Updating

Test a widget in a standalone window without restarting Plasma:

```bash
plasmoidviewer -a ./plaingoals
```

Apply local edits to an already-installed widget:

```bash
kpackagetool6 --type Plasma/Applet --upgrade ./plaingoals
systemctl --user restart plasma-plasmashell
```

---

## Project Structure

Each widget folder follows the standard Plasma 6 Applet layout:

* `metadata.json` — Defines the widget's name, unique ID, icon, version, author, and Plasma 6 compatibility.
* `contents/config/main.xml` — Declares all persistent settings, data types, and default values.
* `contents/config/config.qml` — Registers the **General** and **Appearance** tabs in the right-click Configure dialog.
* `contents/ui/main.qml` — Renders the desktop UI, handles timers/API requests, and formats the ASCII bars.
* `contents/ui/configGeneral.qml` — Builds the **General** settings form and binds inputs to `main.xml`.
* `contents/ui/configAppearance.qml` — Builds the **Appearance** settings form (font, size, colors, layout) and binds inputs to `main.xml`.

---

## Inspiration & Credits

* Widget inspiration: [plaintop](https://github.com/highscrren-dotcom/plaintop)
* Theme & style inspiration: [Plainext for Rainmeter](https://vsthemes.org/en/skins/rainmeter/41409-plainext.html)
* Stock data & FX rates: [Finnhub](https://finnhub.io/) and [Frankfurter](https://frankfurter.dev/)