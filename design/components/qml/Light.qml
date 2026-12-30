import QtQuick

// The pilot light. One per view, beside a word.
//   state: "off", "idle", "warm", "on" (breathes), "alert" (steady red)
Item {
    id: root
    property int size: 6
    readonly property color tone: state === "on" || state === "warm" ? Theme.sel : state === "alert" ? Theme.fault : Theme.faint
    property real glow: 1
    state: "idle"
    implicitWidth: size; implicitHeight: size
    // Three soft rings stand in for a blur, so nothing extra has to be imported.
    Repeater {
        model: root.state === "on" || root.state === "alert" ? 3 : 0
        Rectangle {
            required property int index
            anchors.centerIn: parent
            width: root.size + 4 + index * 6; height: width; radius: width / 2
            color: root.tone; opacity: [0.28, 0.12, 0.06][index] * root.glow
        }
    }
    Rectangle {
        anchors.fill: parent; radius: width / 2
        color: root.state === "off" ? "transparent" : root.tone
        border { width: root.state === "off" ? 1 : 0; color: Theme.faint }
    }
    SequentialAnimation {
        running: root.state === "on" && root.visible && !Theme.still
        loops: Animation.Infinite
        onRunningChanged: if (!running) root.glow = 1
        NumberAnimation { target: root; property: "glow"; from: 1; to: 0.4; duration: Theme.breath / 2; easing.type: Easing.InOutSine }
        NumberAnimation { target: root; property: "glow"; from: 0.4; to: 1; duration: Theme.breath / 2; easing.type: Easing.InOutSine }
    }
}
