import QtQuick

// What every button shares: pointer, keyboard, and one focus mark in ink.
// The mark shows for the keyboard only, as :focus-visible does on the web.
Item {
    id: root
    property bool pressed: tap.pressed || keyDown
    readonly property bool hovered: hover.hovered
    property bool keyDown: false
    property bool byPointer: false
    property real ringOffset: 2
    signal clicked()

    activeFocusOnTab: true
    onActiveFocusChanged: if (!activeFocus) { byPointer = false; keyDown = false }
    onEnabledChanged: if (!enabled) keyDown = false
    Accessible.role: Accessible.Button
    Accessible.focusable: true
    Accessible.onPressAction: root.clicked()

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        id: tap
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onPressedChanged: if (pressed) { root.byPointer = true; root.forceActiveFocus() }
        onTapped: root.clicked()
    }
    Keys.onPressed: e => {
        root.byPointer = false
        if (e.key === Qt.Key_Space || e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { e.accepted = true; if (!e.isAutoRepeat) root.keyDown = true }
    }
    Keys.onReleased: e => {
        if (e.isAutoRepeat || !root.keyDown) return
        e.accepted = true; root.keyDown = false; root.clicked()
    }
    Rectangle {
        z: 1
        anchors { fill: parent; margins: -root.ringOffset - 2 }
        visible: root.activeFocus && !root.byPointer
        color: "transparent"; border { width: 2; color: Theme.text }
    }
}
