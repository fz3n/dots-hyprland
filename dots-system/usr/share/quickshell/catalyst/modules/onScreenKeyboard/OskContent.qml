import qs.modules.common
import qs.services
import "layouts.js" as Layouts
import QtQuick
import QtQuick.Layouts

Item {
    id: root    
    property var layouts: Layouts.byName
    // With several Hyprland layouts, follow the active one; otherwise use the configured layout
    readonly property string xkbLayoutName: HyprlandXkb.layoutCodes.length > 1 ? HyprlandXkb.currentLayoutName.split(" (")[0] : ""
    property var activeLayoutName: layouts.hasOwnProperty(xkbLayoutName) ? xkbLayoutName
        : layouts.hasOwnProperty(Config.options?.osk.layout) ? Config.options.osk.layout
        : Layouts.defaultLayout
    property var currentLayout: layouts[activeLayoutName]

    implicitWidth: keyRows.implicitWidth
    implicitHeight: keyRows.implicitHeight

    ColumnLayout {
        id: keyRows
        anchors.fill: parent
        spacing: 5

        Repeater {
            model: root.currentLayout.keys

            delegate: RowLayout {
                id: keyRow
                required property var modelData
                spacing: 5
                
                Repeater {
                    model: modelData
                    // A normal key looks like this: {label: "a", labelShift: "A", shape: "normal", keycode: 30, type: "normal"}
                    delegate: OskKey { 
                        required property var modelData
                        keyData: modelData
                    }
                }
            }
        }
    }
}
