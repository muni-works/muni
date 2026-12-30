// The example on /components/native. Run it with:
//   qml -I design/dist/qml design/site/src/native/Bench.qml
import QtQuick
import Rhym as R

Rectangle {
    id: bench
    width: 620; height: 780
    color: R.Theme.bg
    Column {
        anchors { fill: parent; margins: 32 }
        spacing: 24
        Item {
            width: parent.width; height: 40
            Row {
                anchors.verticalCenter: parent.verticalCenter; spacing: 12
                R.Light { state: "on"; anchors.verticalCenter: parent.verticalCenter }
                R.Label { text: "Left bench"; font.weight: Font.Medium }
                R.Label { text: "ready"; quiet: true }
            }
            Row {
                anchors.right: parent.right; spacing: 8
                R.Button { text: "Commands"; key: "Ctrl K"; quiet: true; anchors.verticalCenter: parent.verticalCenter }
                R.Stop {}
            }
        }
        Column {
            width: parent.width
            Repeater {
                model: [["base", -170, 170, -35], ["shoulder", -60, 110, 20], ["elbow", 0, 150, 80]]
                R.Scale { required property var modelData; width: parent.width; label: modelData[0]; min: modelData[1]; max: modelData[2]; from: -180; to: 180; marks: 90; unit: "°"; value: modelData[3] }
            }
            R.Scale { width: parent.width; label: "forearm"; min: -180; max: 180; marks: 90; unit: "°"; lost: true }
        }
        R.Scale { width: parent.width; label: "speed"; unit: "%"; step: 5; digits: 0; value: 40 }
        Row {
            spacing: 8
            R.Button { text: "Save this pose" }
            R.Button { text: "Get started"; main: true }
            R.Button { text: "Delete"; arm: "Delete 3 recordings" }
            R.Button { text: "Send"; enabled: false }
        }
        Row {
            spacing: 32
            R.Chips { options: ["soft", "normal", "firm"]; current: "normal" }
            R.Toggle { text: "Slow near people"; on: true }
            R.Toggle { text: "Speak out loud" }
        }
        Column {
            width: parent.width
            R.Entry { width: parent.width; text: "wave"; detail: "4 poses" }
            R.Entry { width: parent.width; text: "reach for the cup"; detail: "3 poses"; picked: true; done: 0.4; R.Button { text: "Delete"; quiet: true } R.Button { text: "Play" } }
        }
        Row {
            spacing: 32
            R.Field { label: "Reach limit"; text: "900"; unit: "mm"; wrong: "The arm reaches 812 mm." }
            R.Field { label: "Name this arm"; text: "left bench"; help: "Shown on its screen and its label." }
        }
    }
}
