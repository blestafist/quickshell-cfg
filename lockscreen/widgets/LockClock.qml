import QtQuick
import "../../theme" as Theme

Column {
    id: root

    property date now: new Date()
    property bool large: false
    property bool compact: false
    readonly property real timeSize: Math.min(
        compact ? 120 : large ? 520 : 220,
        width / 2.65)

    Item {
        width: parent.width
        height: timeRow.height

        Row {
            id: timeRow
            x: (parent.width - width) / 2
            spacing: 0

            Text {
                text: Qt.formatTime(root.now, "HH")
                color: Theme.Theme.textPrimary
                font.family: "Roboto"
                font.pixelSize: root.timeSize
                font.weight: Font.Light
                font.letterSpacing: -root.timeSize * 0.02
            }
            Text {
                text: ":"
                color: Theme.Theme.accent
                font.family: "Roboto"
                font.pixelSize: root.timeSize
                font.weight: Font.Light
                font.letterSpacing: -root.timeSize * 0.02
            }
            Text {
                text: Qt.formatTime(root.now, "mm")
                color: Theme.Theme.textPrimary
                font.family: "Roboto"
                font.pixelSize: root.timeSize
                font.weight: Font.Light
                font.letterSpacing: -root.timeSize * 0.02
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }
}
