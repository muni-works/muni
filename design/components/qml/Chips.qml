import QtQuick

// One of a few: the picked one is lit and underlined.
// Chips { options: ["soft", "normal", "firm"]; current: "normal"; onPicked: v => … }
Rectangle {
    id: root
    property var options: []
    property string current
    signal picked(string value)
    function pick(v) { if (v === current) return; current = v; picked(v) }

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.control
    color: Theme.raised
    border { width: Theme.name === "hc" ? 2 : 0; color: Theme.edge }
    Row {
        id: row
        Repeater {
            id: chips
            model: root.options
            Pressable {
                id: chip
                required property string modelData
                required property int index
                readonly property bool on: modelData === root.current
                width: word.implicitWidth + 28; height: root.height
                ringOffset: -2
                activeFocusOnTab: on
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData
                Accessible.checked: on
                onClicked: root.pick(modelData)
                function go(d) {
                    const next = chips.itemAt((index + d + chips.count) % chips.count)
                    next.forceActiveFocus(); root.pick(next.modelData)
                }
                Keys.onLeftPressed: go(-1)
                Keys.onRightPressed: go(1)
                Rectangle { anchors.fill: parent; visible: chip.on; color: Theme.hover }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 2; visible: chip.on; color: Theme.text }
                Label { id: word; anchors.centerIn: parent; text: chip.modelData; color: chip.on || chip.hovered ? Theme.text : Theme.label }
            }
        }
    }
}
