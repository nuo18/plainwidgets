# plainwidgets
To apply update:
kpackagetool6 --type Plasma/Applet --upgrade .

To see update:
systemctl --user restart plasma-plasmashell

To install widget on home:
kpackagetool6 --type Plasma/Applet --install .

to checkout widget:
plasmoidviewer -a .

what evertything does

metadata.json — Tells Plasma the widget's name, unique ID, icon, version, and that it is a Plasma 6 applet.

contents/config/main.xml — Defines every saved setting, its data type, and its default value so Plasma persists them across reboots.

contents/config/config.qml — Registers the sidebar tabs (General, Appearance) in the right-click Configure window.

contents/ui/main.qml — Renders the desktop widget UI, runs the 1-second timer, and calculates the countdown, pace, and ASCII bars.

contents/ui/configGeneral.qml — Builds the General settings form (goal, dates, unit checkboxes, reset button) and syncs inputs to main.xml.

contents/ui/configAppearance.qml — Builds the Appearance settings form (font, size, color pickers) and syncs inputs to main.xml.

Inspiration: https://github.com/highscrren-dotcom/plaintop
Theme and Style inpiration: https://vsthemes.org/en/skins/rainmeter/41409-plainext.html


