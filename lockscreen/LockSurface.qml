import QtQuick
import Quickshell.Wayland
import "../config" as Config
import "../theme" as Theme

WlSessionLockSurface {
    id: surface
    required property var auth
    required property bool secured
    required property bool departing
    color: Theme.Theme.background
    readonly property bool primaryOutput: !screen || screen.name === Config.MachineConfig.primaryMonitor

    LockView {
        anchors.fill: parent
        auth: surface.auth
        secured: surface.secured
        departing: surface.departing
        showUI: surface.primaryOutput
    }
}
