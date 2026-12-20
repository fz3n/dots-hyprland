import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

// Time in brackets, e.g. "[ 18:22 ]". The date is in the hover popup.
Item {
    id: root
    property color color: Appearance.colors.colOnLayer1
    implicitWidth: rowLayout.implicitWidth
    implicitHeight: rowLayout.implicitHeight

    component Bracket: StyledText {
        font.pixelSize: Appearance.font.pixelSize.larger
        color: Appearance.colors.colTertiaryActive
    }

    RowLayout {
        id: rowLayout
        anchors.centerIn: parent
        spacing: 2

        Bracket { text: "[" }
        StyledText {
            font.pixelSize: Appearance.font.pixelSize.large
            color: root.color
            text: DateTime.time
        }
        Bracket { text: "]" }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: !Config.options.bar.tooltips.clickToShow
        // Let clicks through to the sidebar button unless they open the popup
        acceptedButtons: Config.options.bar.tooltips.clickToShow ? Qt.LeftButton : Qt.NoButton

        ClockWidgetPopup {
            hoverTarget: mouseArea
        }
    }
}
