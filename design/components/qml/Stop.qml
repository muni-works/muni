import QtQuick

// One press, always there, never armed. A software stop, not the e-stop.
// It acts on the way down, not on release.
Pressable {
    id: root
    signal stop()
    implicitWidth: 96
    implicitHeight: Theme.touch ? 56 : 40
    Accessible.name: "Stop"
    onPressedChanged: if (pressed) stop()
    Rectangle { anchors.fill: parent; color: Theme.fault; opacity: root.pressed ? 0.85 : 1 }
    Label { anchors.centerIn: parent; text: "Stop"; font.weight: Font.DemiBold; color: Theme.name === "light" ? "#ffffff" : "#000000" }
}
