import QtQuick
import "Feel.mjs" as Feel

// A value you can grab: the same part as <rhym-scale> on the web, with the same feel.
//   Scale { label: "shoulder"; min: -60; max: 110; from: -180; to: 180; unit: "°"; value: 20 }
// from/to: what the scale draws; give a group the same pair and their zeros line up.
// at: where it really is, when that lags behind. home: where it catches.
Item {
    id: root
    property string label
    property string unit
    property real min: 0
    property real max: 100
    property real from: min
    property real to: max
    property real home: min <= 0 && max >= 0 ? 0 : min
    property real step: 1
    property real marks: fine * 5
    property real value: home
    property real at: value
    property bool lost: false
    property int nameWidth: 72
    property int numWidth: 84
    /// The value is changing under the hand.
    signal moved(real value)
    /// It was let go, typed or stepped.
    signal settled(real value)
    /// An arrow is held: 1 or -1, then 0. Set `machine` and the arrows only say so.
    signal jog(int way)
    property bool machine: false

    readonly property bool held: drag.dragging
    readonly property bool active: hover.hovered || activeFocus || held || way !== 0
    readonly property string typed: entry
    property string entry: ""
    property int way: 0
    readonly property real span: to - from
    readonly property real fine: Feel.marks(span)
    readonly property var range: ({ min: min, max: max, home: home })
    /// After the point. Defaults to enough for a tenth of a step.
    property int digits: { const s = String(step / 10); return s.includes(".") ? s.split(".")[1].length : 0 }
    readonly property real tenth: Math.max(step / 10, Math.pow(10, -digits)) // what Shift moves by

    function format(v) { const s = Math.abs(v).toFixed(digits); return (v < 0 && Number(s) !== 0 ? "−" : "") + s }
    function set(v, done) {
        const next = Feel.clamp(v, range)
        if (next !== value) { value = next; moved(next) }
        if (done) settled(next)
    }
    function nudge(d) {
        if (way === d) return
        way = d; jog(d)
        if (!machine) { if (d) repeat.step(); else settled(value) }
    }
    function place(v) { return (v - from) / span * track.width }

    implicitWidth: 440
    implicitHeight: Theme.touch ? 56 : 52
    activeFocusOnTab: true
    onActiveFocusChanged: if (!activeFocus) entry = ""
    onEnabledChanged: if (!enabled) { entry = ""; nudge(0) }
    Accessible.role: Accessible.Slider
    Accessible.name: label
    Accessible.description: lost ? "no signal" : format(value) + " " + unit
    Timer { id: repeat; interval: 60; repeat: true; running: root.way !== 0 && !root.machine; onTriggered: step(); function step() { root.set(Feel.snap(root.value + root.way * root.step, root.step), false) } }

    HoverHandler { id: hover; enabled: root.enabled; cursorShape: Qt.SizeHorCursor }
    Rectangle { x: -14; width: 3; anchors { top: parent.top; bottom: parent.bottom; margins: 14 } color: Theme.text; visible: root.activeFocus }
    Label { anchors.verticalCenter: parent.verticalCenter; text: root.label; color: root.lost ? Theme.fault : root.active ? Theme.text : Theme.label }

    MouseArea {
        id: drag
        property real last; property real raw; property real slow; property bool dragging: false
        anchors.fill: parent
        enabled: root.enabled && !root.lost
        preventStealing: true
        cursorShape: Qt.SizeHorCursor
        onPressed: m => { last = m.x; raw = Feel.unfeel(root.value, root.range, root.span); slow = root.value; root.entry = "" }
        onPositionChanged: m => {
            const d = (m.x - last) / track.width * root.span; last = m.x
            if (!d) return
            dragging = true
            if (m.modifiers & Qt.ShiftModifier) { slow = Feel.clamp(slow + d * 0.1, root.range); raw = Feel.unfeel(slow, root.range, root.span); root.set(Feel.snap(slow, root.tenth), false) }
            else { raw += d; slow = Feel.feel(raw, root.range, root.span); root.set(Feel.snap(slow, root.step), false) }
        }
        onReleased: end()
        onCanceled: end()
        function end() { if (dragging) { dragging = false; root.settled(root.value) } else root.forceActiveFocus() }
    }

    Item {
        id: track
        anchors { left: parent.left; leftMargin: root.nameWidth + 8; right: parent.right; rightMargin: root.numWidth + 8; verticalCenter: parent.verticalCenter }
        height: 26
        component Line: Rectangle { color: Theme.lineHi; width: 1 }
        Item {
            anchors.fill: parent
            opacity: root.active ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.overlay } }
            Repeater { model: Math.max(0, Math.floor(root.max / root.fine) - Math.ceil(root.min / root.fine) + 1); Line { required property int index; x: root.place((Math.ceil(root.min / root.fine) + index) * root.fine); y: 10; height: 4 } }
        }
        Repeater { model: Math.max(0, Math.floor(root.max / root.marks) - Math.ceil(root.min / root.marks) + 1); Line { required property int index; x: root.place((Math.ceil(root.min / root.marks) + index) * root.marks); y: 7; height: 7 } }
        Line { x: root.place(root.min); y: 14; width: root.place(root.max) - x; height: 1 }
        Line { x: root.place(root.home); height: 14; color: Theme.label }
        Repeater { model: [root.min, root.max]; Line { required property real modelData; x: root.place(modelData); y: 5; height: 9; color: Theme.label } }
        Rectangle { y: 13; height: 3; x: Math.min(root.place(root.home), root.place(root.at)); width: Math.abs(root.place(root.at) - root.place(root.home)); color: Theme.text; visible: !root.lost }
        Rectangle { y: 2; height: 18; width: root.held ? 3 : 2; x: root.place(root.value) - width / 2; color: Theme.text; visible: root.enabled && !root.lost }
        Repeater {
            model: [-1, 1]
            Item {
                id: end
                required property int modelData
                readonly property real limit: modelData < 0 ? root.min : root.max
                x: root.place(limit)
                opacity: root.active ? 1 : 0
                Label { y: 19; x: -width / 2; font.pixelSize: 11; quiet: true; text: String(end.limit).replace("-", "−") }
                Label { y: -1; x: end.modelData * 14 - width / 2; font.pixelSize: 18; text: end.modelData < 0 ? "‹" : "›"; visible: root.enabled && !root.lost; color: root.way === end.modelData || arrow.containsMouse ? Theme.text : Theme.label }
                MouseArea {
                    id: arrow
                    x: end.modelData * 14 - 12; y: -4; width: 24; height: 28
                    enabled: root.enabled && !root.lost; hoverEnabled: true; preventStealing: true
                    // Letting go, sliding off and losing the window all stop it.
                    onPressed: root.nudge(end.modelData)
                    onReleased: root.nudge(0)
                    onCanceled: root.nudge(0)
                    onContainsMouseChanged: if (!containsMouse && pressed) root.nudge(0)
                }
            }
        }
    }
    Row {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        spacing: word ? 5 : 1
        readonly property bool word: /[a-z]/i.test(root.unit)
        Label {
            id: num
            text: root.lost ? "lost" : root.entry !== "" ? root.entry.replace("-", "−") : root.format(root.at)
            font.pixelSize: Theme.reading; color: root.lost ? Theme.fault : Theme.text
            Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 2; color: Theme.caret; visible: root.entry !== "" }
        }
        Label { text: root.unit; quiet: true; visible: !root.lost; font.pixelSize: parent.word ? Theme.body : Theme.reading; anchors.baseline: num.baseline }
    }

    Keys.onPressed: e => {
        if (!enabled || lost || e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
        const d = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_PageDown]: -10, [Qt.Key_PageUp]: 10 }[e.key]
        e.accepted = true
        if (d) { entry = ""; set(Feel.snap(value + d * (e.modifiers & Qt.ShiftModifier ? tenth : step), tenth), true) }
        else if (e.key === Qt.Key_Home) set(min, true)
        else if (e.key === Qt.Key_End) set(max, true)
        else if (/^[\d.]$/.test(e.text) || (e.text === "-" && entry === "")) { if (entry.length < 6) entry += e.text }
        else if (e.key === Qt.Key_Backspace && entry !== "") entry = entry.slice(0, -1)
        else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && entry !== "") { const v = Number(entry); entry = ""; if (Number.isFinite(v)) set(Feel.snap(v, Math.pow(10, -digits)), true) }
        else if (e.key === Qt.Key_Escape && entry !== "") entry = ""
        else e.accepted = false
    }
}
