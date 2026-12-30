import QtQuick

// Button { text: "Save this pose"; onClicked: … }
//   main   the one orange button
//   quiet  the second choice, no surface until you point at it
//   arm    two presses: names what the second one does, and lets go after 4 s
//   key    the shortcut that does the same thing
Pressable {
    id: root
    property string text
    property string key
    property string arm
    property bool main: false
    property bool quiet: false
    property bool armed: false
    /// The press that counts: the only one, or the second when `arm` is set.
    signal confirmed()

    implicitWidth: row.implicitWidth + 24
    implicitHeight: Theme.control
    Accessible.name: words.text
    onClicked: {
        if (arm === "" || armed) { armed = false; confirmed() } else armed = true
    }
    onActiveFocusChanged: if (!activeFocus) armed = false
    Timer { interval: 4000; running: root.armed; onTriggered: root.armed = false }

    Rectangle {
        anchors.fill: parent
        color: !root.enabled ? "transparent"
            : root.main ? (root.hovered || root.pressed ? Theme.selPress : Theme.sel)
            : root.pressed ? Theme.press
            : root.hovered && !root.armed ? (root.quiet ? Theme.raised : Theme.hover)
            : root.quiet ? "transparent" : Theme.raised
        border { width: Theme.name === "hc" && !root.quiet && root.enabled ? 2 : 0; color: Theme.edge }
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Label {
            id: words
            text: root.armed ? root.arm : root.text
            font.weight: root.quiet ? Font.Normal : Font.Medium
            color: !root.enabled ? Theme.faint : root.armed ? Theme.fault : root.main ? Theme.selInk : root.quiet && !root.hovered ? Theme.label : Theme.text
        }
        Label { text: root.key; visible: text !== "" && !Theme.touch; color: root.main ? Theme.selInk : Theme.label }
    }
}
