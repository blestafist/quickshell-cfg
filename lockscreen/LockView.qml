import QtQuick
import "../theme" as Theme
import "config" as Config
import "widgets"

FocusScope {
    id: view
    required property var auth
    property bool secured: false
    property bool departing: false
    property bool preview: false
    property bool showUI: true
    property real reveal: 0
    readonly property bool landscape: width >= 960 && width > height * 1.2
    readonly property bool compact: height < 680 && !landscape
    readonly property real inset: Math.max(20, Math.min(64, width * 0.055))
    readonly property bool wallpaperReady: wallpaperImage.status === Image.Ready
    readonly property url wallpaperSource: Theme.Theme.wallpaper
        ? (Theme.Theme.wallpaper.indexOf("/") === 0
            ? "file://" + Theme.Theme.wallpaper
            : Theme.Theme.wallpaper)
        : ""

    focus: true
    clip: true

    Component.onCompleted: {
        reveal = 1
        forceActiveFocus()
    }
    onVisibleChanged: if (visible) forceActiveFocus()
    Behavior on reveal {
        enabled: Config.LockConfig.animationsEnabled
        NumberAnimation { duration: 520; easing.type: Easing.OutCubic }
    }

    Keys.onEscapePressed: {
        if (view.auth.active || view.auth.coolingDown)
            view.auth.reset()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.Theme.background
    }

    Image {
        id: wallpaperImage
        anchors.fill: parent
        source: view.wallpaperSource
        sourceSize.width: view.width
        sourceSize.height: view.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        smooth: true
        opacity: view.wallpaperReady ? 1 : 0
        Behavior on opacity {
            enabled: Config.LockConfig.animationsEnabled
            NumberAnimation { duration: 280 }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: view.wallpaperReady
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.34) }
            GradientStop { position: 0.55; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.52) }
            GradientStop { position: 1.0; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.78) }
        }
    }

    Item {
        id: composition
        visible: view.showUI
        width: view.width - 2 * view.inset
        x: view.inset
        height: layout.implicitHeight
        y: Math.max(20, (view.height - height) / 2 - view.height * 0.04)
        opacity: view.departing ? 0 : view.reveal
        transform: Translate { y: view.departing ? -14 : (1 - view.reveal) * 20 }
        Behavior on opacity {
            enabled: Config.LockConfig.animationsEnabled
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        Column {
            id: layout
            width: parent.width
            spacing: view.compact ? 24 : 52

            LockClock {
                width: layout.width
                large: view.landscape
                compact: view.compact
            }

            Item {
                width: layout.width
                height: authCard.height

                AuthCard {
                    id: authCard
                    auth: view.auth
                    autoStart: view.showUI
                    compact: view.compact
                    width: Math.min(560, view.width - 2 * view.inset)
                    x: (parent.width - width) / 2
                }
            }
        }
    }
}
