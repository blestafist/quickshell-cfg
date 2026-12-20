import QtQuick
import "../../config" as Config
import "../../theme" as Theme

FocusScope {
    id: root
    property date today: new Date()
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property int direction: 1
    readonly property int offset: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property bool onToday: year === today.getFullYear() && month === today.getMonth()
    readonly property int cell: 46
    readonly property int cellWidth: 68
    readonly property bool animate: Config.ShellConfig.animationsEnabled
    signal closeRequested()
    implicitWidth: cellWidth * 7
    implicitHeight: 64 + 30 + cell * 6 + 14
    Keys.onEscapePressed: closeRequested()
    Keys.onLeftPressed: shift(-1)
    Keys.onRightPressed: shift(1)

    function shift(delta) {
        const d = new Date(year, month + delta, 1)
        direction = delta
        year = d.getFullYear()
        month = d.getMonth()
        if (animate) monthSwap.restart()
    }
    function reset() {
        if (!onToday) shift(today.getFullYear() * 12 + today.getMonth() - (year * 12 + month))
    }
    function activate() {
        today = new Date()
        year = today.getFullYear()
        month = today.getMonth()
        forceActiveFocus()
    }

    WheelHandler { onWheel: event => root.shift(event.angleDelta.y > 0 ? -1 : 1) }

    // Header: large expressive month title, tonal pill controls.
    Item {
        id: header
        width: parent.width
        height: 64

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: -2
            Text {
                text: Qt.locale().standaloneMonthName(root.month)
                color: Theme.Theme.textPrimary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 24
                font.weight: Font.Bold
                font.capitalization: Font.Capitalize
            }
            Text {
                text: root.year
                color: Theme.Theme.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Rectangle {
                id: todayChip
                width: root.onToday ? 0 : 76
                height: 36
                radius: 18
                clip: true
                opacity: root.onToday ? 0 : 1
                color: todayMouse.containsMouse ? Theme.Theme.accent : Theme.Theme.surfaceRaised
                Behavior on width { NumberAnimation { duration: root.animate ? 380 : 0; easing.type: Easing.OutBack } }
                Behavior on opacity { NumberAnimation { duration: root.animate ? 180 : 0 } }
                Behavior on color { ColorAnimation { duration: root.animate ? 140 : 0 } }
                Text {
                    anchors.centerIn: parent
                    text: "Today"
                    color: todayMouse.containsMouse ? Theme.Theme.accentText : Theme.Theme.textPrimary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                MouseArea { id: todayMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.reset() }
            }

            Repeater {
                model: [{ icon: "󰅁", d: -1 }, { icon: "󰅂", d: 1 }]
                Rectangle {
                    required property var modelData
                    width: 40; height: 36
                    // Shape morph: pill at rest, squarer when pressed.
                    radius: arrowMouse.pressed ? 10 : 18
                    scale: arrowMouse.pressed ? 0.92 : 1
                    color: arrowMouse.containsMouse ? Theme.Theme.surfaceHover : Theme.Theme.surfaceRaised
                    Behavior on radius { NumberAnimation { duration: root.animate ? 260 : 0; easing.type: Easing.OutBack } }
                    Behavior on scale { NumberAnimation { duration: root.animate ? 260 : 0; easing.type: Easing.OutBack } }
                    Behavior on color { ColorAnimation { duration: root.animate ? 140 : 0 } }
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData.icon
                        color: Theme.Theme.textPrimary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 18
                    }
                    MouseArea { id: arrowMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.shift(parent.modelData.d) }
                }
            }
        }
    }

    Row {
        id: weekdays
        y: header.height
        Repeater {
            model: 7
            Text {
                required property int index
                width: root.cellWidth; height: 30
                text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat)
                color: index >= 5 ? Theme.Theme.accent : Theme.Theme.textMuted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.capitalization: Font.Capitalize
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Item {
        y: weekdays.y + weekdays.height
        width: parent.width
        height: root.cell * 6
        clip: true

        Grid {
            id: grid
            property real slide: 0
            x: slide
            columns: 7

            Repeater {
                model: 42
                Item {
                    id: dayCell
                    required property int index
                    readonly property date day: new Date(root.year, root.month, 1 - root.offset + index)
                    readonly property bool inMonth: day.getMonth() === root.month
                    readonly property bool isToday: day.toDateString() === root.today.toDateString()
                    readonly property bool weekend: index % 7 >= 5
                    width: root.cellWidth; height: root.cell

                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.height - 6; height: width
                        // Today is a soft square that blooms into a circle on hover.
                        radius: dayCell.isToday ? (dayMouse.containsMouse ? width / 2 : 13) : width / 2
                        scale: dayMouse.pressed ? 0.88 : dayMouse.containsMouse || dayCell.isToday ? 1 : 0.6
                        color: dayCell.isToday ? Theme.Theme.accent : Theme.Theme.surfaceHover
                        opacity: dayCell.isToday || dayMouse.containsMouse ? 1 : 0
                        Behavior on radius { NumberAnimation { duration: root.animate ? 320 : 0; easing.type: Easing.OutBack } }
                        Behavior on scale { NumberAnimation { duration: root.animate ? 320 : 0; easing.type: Easing.OutBack } }
                        Behavior on opacity { NumberAnimation { duration: root.animate ? 160 : 0 } }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: dayCell.day.getDate()
                        color: dayCell.isToday ? Theme.Theme.accentText : !dayCell.inMonth ? Theme.Theme.textMuted : dayCell.weekend ? Theme.Theme.accent : Theme.Theme.textPrimary
                        opacity: dayCell.inMonth || dayCell.isToday ? 1 : 0.4
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: dayCell.isToday ? 15 : 14
                        font.weight: dayCell.isToday ? Font.Black : Font.Medium
                    }
                    MouseArea { id: dayMouse; anchors.fill: parent; hoverEnabled: true }
                }
            }
        }
    }

    ParallelAnimation {
        id: monthSwap
        NumberAnimation { target: grid; property: "slide"; from: root.direction * 36; to: 0; duration: 420; easing.type: Easing.OutBack }
        NumberAnimation { target: grid; property: "opacity"; from: 0; to: 1; duration: 220; easing.type: Easing.OutCubic }
    }
}
