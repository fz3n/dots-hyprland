import qs
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

/**
 * IPC and keybind plumbing for a panel whose open state is a GlobalStates flag.
 *
 *   PanelControls { name: "cheatsheet"; stateName: "cheatsheetOpen"; description: "cheatsheet" }
 *
 * gives `qs ipc call cheatsheet toggle|open|close` and the global shortcut
 * "quickshell:cheatsheetToggle" (bind it with hl.dsp.global("quickshell:cheatsheetToggle")).
 */
Scope {
    id: root

    required property string name // IPC target
    required property string stateName // GlobalStates property holding the open state
    property string shortcutName: name + "Toggle"
    property string description: name

    readonly property bool isOpen: GlobalStates[root.stateName]

    function setOpen(value: bool): void {
        GlobalStates[root.stateName] = value;
    }

    function toggleOpen(): void {
        root.setOpen(!root.isOpen);
    }

    IpcHandler {
        target: root.name

        function toggle(): void {
            root.toggleOpen();
        }
        function open(): void {
            root.setOpen(true);
        }
        function close(): void {
            root.setOpen(false);
        }
    }

    GlobalShortcut {
        name: root.shortcutName
        description: "Toggles " + root.description + " on press"
        onPressed: root.toggleOpen()
    }
}
