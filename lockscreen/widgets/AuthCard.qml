import QtQuick
import QtQuick.Controls
import Quickshell
import "../config" as Config
import "../../theme" as Theme

FocusScope {
    id: card
    required property var auth
    property bool compact: false
    property bool autoStart: true
    readonly property int fieldSize: compact ? 56 : 76
    readonly property bool readyToSubmit: auth.canRespond && response.text.length > 0
    readonly property string promptLabel: {
        let text = String(auth.waiting ? (auth.prompt || "") : "").replace(/[:：]\s*$/, "").trim()
        if (!text || text === "Authentication")
            return auth.responseVisible ? "Response" : "Password"
        return text
    }
    readonly property string statusLine: auth.waiting && !auth.failed
        ? ""
        : auth.statusMessage === "Enter your password to unlock" ? "" : auth.statusMessage
    implicitWidth: 560
    implicitHeight: column.implicitHeight

    function startIfReady() {
        if (card.autoStart && card.auth.canBegin)
            card.auth.begin()
    }

    function focusInput() {
        if (!card.autoStart)
            return
        if (card.auth.canRespond)
            response.forceActiveFocus()
        else
            submit.forceActiveFocus()
    }

    Component.onCompleted: {
        if (!card.autoStart)
            return
        Qt.callLater(card.startIfReady)
        Qt.callLater(card.focusInput)
    }

    Column {
        id: column
        width: parent.width
        spacing: card.compact ? 8 : 10

        Row {
            width: parent.width
            height: card.fieldSize
            spacing: card.compact ? 8 : 12

            TextField {
                id: response
                objectName: "responseInput"
                width: parent.width - submit.width - parent.spacing
                height: parent.height
                enabled: card.auth.canRespond
                echoMode: card.auth.responseVisible ? TextInput.Normal : TextInput.Password
                passwordMaskDelay: 0
                maximumLength: Config.LockConfig.maxSecretLength
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                placeholderText: card.promptLabel
                placeholderTextColor: Theme.Theme.textSecondary
                Accessible.name: card.auth.prompt
                color: Theme.Theme.textPrimary
                selectionColor: Theme.Theme.accent
                selectedTextColor: Theme.Theme.accentText
                font.family: "Roboto"
                font.pixelSize: card.compact ? 16 : 22
                font.weight: Font.Regular
                leftPadding: card.compact ? 20 : 28
                rightPadding: card.compact ? 16 : 22
                verticalAlignment: TextInput.AlignVCenter
                passwordCharacter: "•"
                onAccepted: if (card.auth.canRespond) card.auth.respond(text)
                Keys.onEscapePressed: {
                    clear()
                    if (card.auth.active || card.auth.coolingDown || card.auth.failed)
                        card.auth.reset()
                }
                background: Rectangle {
                    radius: height / 2
                    color: Qt.rgba(Theme.Theme.surface.r, Theme.Theme.surface.g, Theme.Theme.surface.b, 0.76)
                    border.width: response.activeFocus ? 2 : 1
                    border.color: card.auth.failed
                        ? Qt.rgba(Theme.Theme.danger.r, Theme.Theme.danger.g, Theme.Theme.danger.b, 0.8)
                        : response.activeFocus
                            ? Theme.Theme.accent
                            : Qt.rgba(Theme.Theme.textPrimary.r, Theme.Theme.textPrimary.g, Theme.Theme.textPrimary.b, 0.14)
                    Behavior on border.color {
                        enabled: Config.LockConfig.animationsEnabled
                        ColorAnimation { duration: 140 }
                    }
                }
            }

            Button {
                id: submit
                width: card.fieldSize
                height: card.fieldSize
                enabled: card.auth.canBegin || card.readyToSubmit
                Accessible.name: "Unlock"
                onClicked: card.auth.waiting ? card.auth.respond(response.text) : card.auth.begin()
                scale: down ? 0.94 : 1
                Behavior on scale {
                    enabled: Config.LockConfig.animationsEnabled
                    NumberAnimation { duration: down ? 80 : 160; easing.type: Easing.OutCubic }
                }
                contentItem: Text {
                    text: "→"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: submit.enabled ? Theme.Theme.accentText : Theme.Theme.textMuted
                    font.family: "Roboto"
                    font.pixelSize: card.compact ? 22 : 30
                    font.weight: Font.Medium
                }
                background: Rectangle {
                    radius: width / 2
                    color: submit.enabled ? Theme.Theme.accent : Theme.Theme.surfaceRaised
                    border.width: submit.visualFocus ? 2 : 0
                    border.color: Theme.Theme.textPrimary
                    opacity: submit.down ? 0.82 : submit.hovered ? 0.92 : 1
                    Behavior on color {
                        enabled: Config.LockConfig.animationsEnabled
                        ColorAnimation { duration: 140 }
                    }
                    Behavior on opacity {
                        enabled: Config.LockConfig.animationsEnabled
                        NumberAnimation { duration: 120 }
                    }
                }
            }
        }

        Text {
            width: parent.width
            height: card.compact ? 18 : 24
            text: card.statusLine
            color: card.auth.failed ? Theme.Theme.danger : Theme.Theme.textSecondary
            font.family: "Roboto"
            font.pixelSize: card.compact ? 12 : 15
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            opacity: text.length > 0 ? 1 : 0
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }
    }

    Connections {
        target: card.auth
        function onClearInput() { response.clear() }
        function onCanBeginChanged() {
            if (card.autoStart && card.auth.canBegin)
                Qt.callLater(card.startIfReady)
        }
        function onWaitingChanged() {
            if (card.autoStart)
                Qt.callLater(card.focusInput)
        }
    }
}
