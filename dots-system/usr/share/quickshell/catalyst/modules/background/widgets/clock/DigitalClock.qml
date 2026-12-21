pragma ComponentBehavior: Bound

import qs.services
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: clockColumn
    spacing: 4

    property bool isVertical: Config.options.background.widgets.clock.digital.vertical
    property bool outlined: Config.options.background.widgets.clock.digital.outline
    property color colText: Appearance.colors.colOnSecondaryContainer
    property var textHorizontalAlignment: Text.AlignHCenter
    // Tertiary accent at the opposite lightness of the text, so one of the two always stands out from the wallpaper.
    // Partly transparent so it stays soft on mid-tone wallpapers.
    property color colOutline: ColorUtils.transparentize(ColorUtils.colorWithLightness(Appearance.colors.colTertiary, colText.hslLightness > 0.5 ? 0.12 : 0.8), 0.45)

    component OutlinedClockText: ClockText {
        color: clockColumn.colText
        style: clockColumn.outlined ? Text.Outline : Text.Raised
        styleColor: clockColumn.outlined ? clockColumn.colOutline : Appearance.colors.colShadow
    }

    // Time
    OutlinedClockText {
        id: timeTextTop
        text: clockColumn.isVertical ? DateTime.time.split(":")[0].padStart(2, "0") : DateTime.time
        horizontalAlignment: Text.AlignHCenter
        font {
            pixelSize: Config.options.background.widgets.clock.digital.font.size
            weight: Config.options.background.widgets.clock.digital.font.weight
            family: Config.options.background.widgets.clock.digital.font.family
            variableAxes: ({
                    "wdth": Config.options.background.widgets.clock.digital.font.width,
                    "ROND": Config.options.background.widgets.clock.digital.font.roundness
                })
        }
    }

    Loader {
        Layout.topMargin: -40
        Layout.fillWidth: true
        active: clockColumn.isVertical
        visible: active
        sourceComponent: OutlinedClockText {
            id: timeTextBottom
            text: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")
            horizontalAlignment: clockColumn.textHorizontalAlignment
            font {
                pixelSize: timeTextTop.font.pixelSize
                weight: timeTextTop.font.weight
                family: timeTextTop.font.family
                variableAxes: timeTextTop.font.variableAxes
            }
        }
    }

    // Date
    OutlinedClockText {
        visible: Config.options.background.widgets.clock.digital.showDate
        Layout.topMargin: -20
        Layout.fillWidth: true
        text: DateTime.longDate
        horizontalAlignment: clockColumn.textHorizontalAlignment
    }

    // Quote
    OutlinedClockText {
        visible: Config.options.background.widgets.clock.quote.enable && Config.options.background.widgets.clock.quote.text.length > 0
        font.pixelSize: Appearance.font.pixelSize.normal
        text: Config.options.background.widgets.clock.quote.text
        animateChange: false
        horizontalAlignment: clockColumn.textHorizontalAlignment
    }
}
