import QtQuick

// A label, a line to write on, and one line of help or what went wrong.
Item {
    id: root
    property string label
    property string help
    property string wrong
    property string unit
    property alias text: input.text
    property alias input: input
    signal accepted()

    implicitWidth: 260
    implicitHeight: col.implicitHeight
    Column {
        id: col
        width: parent.width
        spacing: 6
        Label { text: root.label }
        Rectangle {
            width: parent.width; height: Theme.touch ? 48 : 36
            color: hover.hovered && !input.activeFocus ? Theme.hover : Theme.raised
            border { width: Theme.name === "hc" ? 2 : 0; color: Theme.edge }
            HoverHandler { id: hover; cursorShape: Qt.IBeamCursor }
            TapHandler { onTapped: input.forceActiveFocus() }
            TextInput {
                id: input
                anchors { left: parent.left; right: unit.left; leftMargin: 12; rightMargin: 8; verticalCenter: parent.verticalCenter }
                clip: true
                activeFocusOnTab: true
                color: Theme.text; selectionColor: Theme.sel; selectedTextColor: Theme.selInk
                font { family: Theme.sans; pixelSize: 15 }
                cursorDelegate: Rectangle { width: 2; color: Theme.caret; visible: input.activeFocus }
                Accessible.name: root.label
                Accessible.description: root.wrong || root.help
                onAccepted: root.accepted()
            }
            Label { id: unit; anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } text: root.unit; quiet: true }
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: input.activeFocus || root.wrong !== "" ? 2 : 1
                color: root.wrong !== "" ? Theme.fault : input.activeFocus ? Theme.text : Theme.edge
            }
        }
        Label { width: parent.width; wrapMode: Text.Wrap; font.pixelSize: 13; text: root.wrong || root.help; visible: text !== ""; color: root.wrong !== "" ? Theme.fault : Theme.label }
    }
}
