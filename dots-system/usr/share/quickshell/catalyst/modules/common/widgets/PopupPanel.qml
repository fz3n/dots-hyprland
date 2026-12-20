import qs.services
import QtQuick
import Quickshell

/**
 * A layer-shell panel that closes like a popup. While it exists it is part of the
 * shared focus grab, so clicking outside it emits dismissed(). Create it from a
 * Loader that is active while the panel is open, and close the panel in onDismissed.
 */
PanelWindow {
    id: root

    signal dismissed()

    color: "transparent"

    Component.onCompleted: GlobalFocusGrab.addDismissable(root)
    Component.onDestruction: GlobalFocusGrab.removeDismissable(root)

    Connections {
        target: GlobalFocusGrab
        function onDismissed() {
            root.dismissed();
        }
    }
}
