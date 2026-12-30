import QtQuick

// On is a filled square. Never a sliding switch, never orange.
Pressable {
    id: root
    property string text
    property bool on: false
    signal toggled(bool on)
    implicitWidth: row.implicitWidth
    implicitHeight: Theme.control
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: on
    onClicked: { on = !on; toggled(on) }
    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Rectangle {
            width: 12; height: 12
            anchors.verticalCenter: parent.verticalCenter
            color: root.on ? (root.enabled ? Theme.text : Theme.faint) : "transparent"
            border { width: root.on ? 0 : 1.5; color: root.hovered ? Theme.text : Theme.edge }
        }
        Label { text: root.text; color: root.enabled ? Theme.text : Theme.faint }
    }
}
