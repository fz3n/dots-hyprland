import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import "calendar_layout.js" as CalendarLayout
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property real headerLeftInset: 0 // Room for a button beside the month name
    readonly property real cellSpacing: 5
    readonly property real cellWidth: Math.max(0, Math.floor((width - cellSpacing * 6) / 7))
    // Square, unless that would make the calendar taller than maxHeight
    property real maxHeight: Infinity
    readonly property real topRowsHeight: headerRow.implicitHeight + weekDaysRow.implicitHeight + cellSpacing * 7
    readonly property real cellHeight: Math.max(0, Math.min(cellWidth, Math.floor((maxHeight - topRowsHeight) / 6)))
    property int monthShift: 0
    readonly property int firstDayOfWeek: Config.options.calendar.firstDayOfWeek
    property date today: new Date()
    property var viewingDate: CalendarLayout.getDateInXMonthsTime(today, monthShift)
    property var calendarLayout: CalendarLayout.getCalendarLayout(viewingDate, monthShift === 0, firstDayOfWeek)
    implicitHeight: calendarColumn.implicitHeight

    // Only reassign when the day changes, so the grid isn't rebuilt every clock tick
    function updateToday(now) {
        if (now.toDateString() !== today.toDateString())
            today = now;
    }

    Connections {
        target: DateTime.clock
        function onDateChanged() {
            updateToday(DateTime.clock.date);
        }
    }

    // The clock can lag behind after a suspend, so also check on open
    Connections {
        target: GlobalStates
        function onSidebarRightOpenChanged() {
            if (GlobalStates.sidebarRightOpen)
                updateToday(new Date());
        }
    }

    Keys.onPressed: (event) => {
        if ((event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)
            && event.modifiers === Qt.NoModifier) {
            if (event.key === Qt.Key_PageDown) {
                monthShift++;
            } else if (event.key === Qt.Key_PageUp) {
                monthShift--;
            }
            event.accepted = true;
        }
    }
    MouseArea {
        anchors.fill: parent
        onWheel: (event) => {
            if (event.angleDelta.y > 0) {
                monthShift--;
            } else if (event.angleDelta.y < 0) {
                monthShift++;
            }
        }
    }

    ColumnLayout {
        id: calendarColumn
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
        spacing: root.cellSpacing

        // Calendar header
        RowLayout {
            id: headerRow
            Layout.fillWidth: true
            Layout.leftMargin: root.headerLeftInset
            spacing: 5
            CalendarHeaderButton {
                clip: true
                buttonText: `${monthShift != 0 ? "• " : ""}${viewingDate.toLocaleDateString(Qt.locale(), "MMMM yyyy")}`
                tooltipText: (monthShift === 0) ? "" : "Jump to current month"
                downAction: () => {
                    monthShift = 0;
                }
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: false
            }
            CalendarHeaderButton {
                forceCircle: true
                downAction: () => {
                    monthShift--;
                }
                contentItem: MaterialSymbol {
                    text: "chevron_left"
                    iconSize: Appearance.font.pixelSize.larger
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colOnLayer1
                }
            }
            CalendarHeaderButton {
                forceCircle: true
                downAction: () => {
                    monthShift++;
                }
                contentItem: MaterialSymbol {
                    text: "chevron_right"
                    iconSize: Appearance.font.pixelSize.larger
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colOnLayer1
                }
            }
        }

        // Week days row
        RowLayout {
            id: weekDaysRow
            Layout.alignment: Qt.AlignHCenter
            Layout.fillHeight: false
            spacing: root.cellSpacing
            Repeater {
                model: CalendarLayout.getWeekDays(firstDayOfWeek)
                delegate: CalendarDayButton {
                    implicitWidth: root.cellWidth
                    implicitHeight: 30
                    day: modelData.day
                    isToday: modelData.today
                    bold: true
                    enabled: false
                }
            }
        }

        // Real week rows
        Repeater {
            id: calendarRows
            // model: calendarLayout
            model: 6
            delegate: RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillHeight: false
                spacing: root.cellSpacing
                Repeater {
                    model: Array(7).fill(modelData)
                    delegate: CalendarDayButton {
                        implicitWidth: root.cellWidth
                        implicitHeight: root.cellHeight
                        day: calendarLayout[modelData][index].day
                        isToday: calendarLayout[modelData][index].today
                    }
                }
            }
        }
    }
}