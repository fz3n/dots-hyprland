import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

MouseArea {
    id: root
    property bool borderless: Config.options.bar.borderless
    readonly property var chargeState: Battery.chargeState
    readonly property bool isCharging: Battery.isCharging
    readonly property bool isPluggedIn: Battery.isPluggedIn
    readonly property real percentage: Battery.percentage
    readonly property bool isLow: percentage <= Config.options.battery.low / 100

    implicitWidth: batteryProgress.implicitWidth
    implicitHeight: batteryProgress.implicitHeight

    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    // Let clicks through to the sidebar button unless they open the popup
    acceptedButtons: Config.options.bar.tooltips.clickToShow ? Qt.LeftButton : Qt.NoButton

    ClippedProgressBar {
        id: batteryProgress
        anchors.centerIn: parent
        value: percentage
        highlightColor: (isLow && !isCharging) ? Appearance.m3colors.m3error : Appearance.colors.colOnSecondaryContainer

        Item {
            anchors.centerIn: parent
            width: batteryProgress.valueBarWidth
            height: batteryProgress.valueBarHeight

            RowLayout {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: (parent.height - height) / 2
                }
                spacing: 0

                MaterialSymbol {
                    id: boltIcon
                    // Grows in from nothing when charging starts and shrinks away when it stops
                    property real reveal: (isCharging && percentage < 1) ? 1 : 0
                    Behavior on reveal {
                        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                    }
                    Layout.alignment: Qt.AlignVCenter
                    Layout.leftMargin: -2 * reveal
                    Layout.rightMargin: -2 * reveal
                    Layout.preferredWidth: implicitWidth * reveal
                    visible: reveal > 0
                    opacity: reveal
                    scale: 0.5 + 0.5 * reveal
                    fill: 1
                    text: "bolt"
                    iconSize: Appearance.font.pixelSize.smaller
                }
                StyledText {
                    Layout.alignment: Qt.AlignVCenter
                    font: batteryProgress.font
                    text: batteryProgress.text
                }
            }
        }
    }

    BatteryPopup {
        id: batteryPopup
        hoverTarget: root
    }
}
