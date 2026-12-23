import QtQuick

// Steady, plain, with the next step. Never fades, takes the focus.
Rectangle {
    id: root
    property string title
    property string text
    property string action
    signal fixed()

    implicitWidth: 400
    implicitHeight: col.implicitHeight + 34
    color: Theme.surface
    onVisibleChanged: if (visible) fix.forceActiveFocus()
    Accessible.role: Accessible.AlertMessage
    Accessible.name: title + ". " + text
    Rectangle { width: 3; height: parent.height; color: Theme.fault }
    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16; leftMargin: 20 }
        spacing: 2
        Label { text: root.title; color: Theme.fault; font.weight: Font.Medium }
        Label { width: parent.width; text: root.text; wrapMode: Text.Wrap; bottomPadding: 10 }
        Button { id: fix; text: root.action; visible: text !== ""; onConfirmed: root.fixed() }
    }
}
