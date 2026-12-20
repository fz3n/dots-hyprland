import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

Item {
    id: root
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(root.QsWindow.window?.screen)
    readonly property Toplevel activeWindow: ToplevelManager.activeToplevel

    property bool focusingThisMonitor: Hyprland.focusedMonitor === root.monitor
    // The largest window on this monitor's workspace, shown when focus is elsewhere.
    // Its title and class come from the live toplevel, not the last IPC snapshot.
    readonly property var biggestWindowData: HyprlandData.biggestWindowForWorkspace(root.monitor?.activeWorkspace?.id)
    readonly property var biggestWindow: {
        const address = root.biggestWindowData?.address;
        if (!address) return null;
        const toplevel = root.monitor?.activeWorkspace?.toplevels.values.find(t => `0x${t.address}` === address);
        return toplevel ? {
            "class": toplevel.wayland?.appId ?? root.biggestWindowData.class,
            "title": toplevel.title
        } : root.biggestWindowData;
    }

    implicitWidth: colLayout.implicitWidth

    ColumnLayout {
        id: colLayout

        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: -4

        StyledText {
            Layout.fillWidth: true
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
            elide: Text.ElideRight
            text: root.focusingThisMonitor && root.activeWindow?.activated && root.biggestWindow ? 
                root.activeWindow?.appId :
                (root.biggestWindow?.class) ?? "Desktop"

        }

        StyledText {
            Layout.fillWidth: true
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer0
            elide: Text.ElideRight
            text: root.focusingThisMonitor && root.activeWindow?.activated && root.biggestWindow ? 
                root.activeWindow?.title :
                (root.biggestWindow?.title) ?? `Workspace ${monitor?.activeWorkspace?.id ?? 1}`
        }

    }

}
