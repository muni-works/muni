import QtQuick

// Words. Set `quiet` for the second thing on a line.
Text {
    property bool quiet: false
    color: quiet ? Theme.label : Theme.text
    font.family: Theme.sans
    font.pixelSize: Theme.body
    textFormat: Text.PlainText
}
