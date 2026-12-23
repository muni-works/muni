import QtQuick

// A row in a list. The picked row shows what you can do with it: its children
// are those buttons. `done` draws a line along the bottom, 0 to 1.
Item {
    id: root
    property string text
    property string detail
    property bool picked: false
    property real done: 0
    default property alias actions: acts.data
    signal pick()

    implicitWidth: 320
    implicitHeight: 44
    Rectangle { anchors.fill: parent; color: Theme.surface; visible: root.picked || press.hovered || over.hovered }
    HoverHandler { id: over }
    Pressable {
        id: press
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; right: acts.visible ? acts.left : parent.right }
        ringOffset: -2
        Accessible.name: root.text
        onClicked: root.pick()
        Row {
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 12
            Label { text: root.text }
            Label { text: root.detail; quiet: true }
        }
    }
    Row { id: acts; anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } spacing: 4; visible: root.picked }
    Rectangle { anchors { left: parent.left; bottom: parent.bottom } height: 2; width: parent.width * root.done; color: Theme.text; visible: root.picked }
}
