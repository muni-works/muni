import QtQuick

// The number first, then what it counts.
Row {
    id: root
    property string value
    property string text
    spacing: 8
    Label { id: num; text: root.value; font.pixelSize: Theme.reading }
    Label { text: root.text; quiet: true; anchors.baseline: num.baseline }
}
