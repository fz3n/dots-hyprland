pragma ComponentBehavior: Bound
import QtQuick
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import Quickshell

StyledFlickable {
    id: root

    required property int length
    property int selectionStart
    property int selectionEnd
    property int cursorPosition

    property color color: Appearance.colors.colPrimary
    property color selectedTextColor: Appearance.colors.colOnSecondaryContainer
    property color selectionColor: Appearance.colors.colSecondaryContainer

    property int charSize: 20

    readonly property list<var> charShapes: [
        MaterialShape.Shape.Clover4Leaf,
        MaterialShape.Shape.Arrow,
        MaterialShape.Shape.Pill,
        MaterialShape.Shape.SoftBurst,
        MaterialShape.Shape.Diamond,
        MaterialShape.Shape.ClamShell,
        MaterialShape.Shape.Pentagon,
    ]

    // One entry per character, so typing or deleting in the middle adds or removes the
    // dot at the cursor and the other dots keep their shapes.
    ListModel {
        id: charModel
    }
    // Wait until the cursor position has caught up with the new length
    onLengthChanged: Qt.callLater(root.syncChars)
    Component.onCompleted: root.syncChars()

    function syncChars() {
        const diff = root.length - charModel.count;
        if (root.length === 0) {
            charModel.clear();
        } else if (diff > 0) {
            // Typed or pasted text ends at the cursor
            const at = Math.max(0, Math.min(root.cursorPosition - diff, charModel.count));
            let prev = at > 0 ? charModel.get(at - 1).shapeIndex : -1;
            const next = at < charModel.count ? charModel.get(at).shapeIndex : -1;
            for (let i = 0; i < diff; i++) {
                // The shape after the previous dot's, but never the same as the next dot's
                let shape = (prev + 1) % root.charShapes.length;
                if (shape === next) shape = (shape + 1) % root.charShapes.length;
                charModel.insert(at + i, { "shapeIndex": shape });
                prev = shape;
            }
        } else if (diff < 0) {
            // Deleted text started at the cursor
            const at = Math.max(0, Math.min(root.cursorPosition, root.length));
            charModel.remove(at, -diff);
        }
    }

    contentWidth: dotsRow.implicitWidth
    contentX: (Math.max(contentWidth - width, 0))
    Behavior on contentX {
        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
    }

    Rectangle {
        id: cursor
        anchors {
            verticalCenter: parent.verticalCenter
            left: parent.left
            leftMargin: root.charSize * root.cursorPosition
        }
        color: root.color
        implicitWidth: 2
        implicitHeight: root.charSize
        Behavior on anchors.leftMargin {
            animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(cursor)
        }
    }

    Row {
        id: dotsRow
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            leftMargin: 4 - 5 // -5 to account for spacing being simulated by char item width
        }
        spacing: 0
        // Slide the other dots aside when one is added or removed in the middle
        move: Transition {
            NumberAnimation {
                properties: "x"
                duration: Appearance.animation.elementMoveFast.duration
                easing.type: Appearance.animation.elementMoveFast.type
                easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
            }
        }

        Repeater {
            model: charModel

            delegate: Rectangle {
                id: charItem
                required property int index
                required property int shapeIndex
                implicitWidth: root.charSize
                implicitHeight: root.charSize
                property bool selected: index >= root.selectionStart && index < root.selectionEnd

                color: ColorUtils.transparentize(root.selectionColor, selected ? 0 : 1)
                
                MaterialShape {
                    id: materialShape
                    anchors.centerIn: parent
                    shape: root.charShapes[charItem.shapeIndex]
                    // Animate on appearance
                    color: charItem.selected ? root.selectedTextColor : root.color
                    implicitSize: 0
                    opacity: 0
                    scale: 0.5
                    Component.onCompleted: {
                        appearAnim.start();
                    }
                    ParallelAnimation {
                        id: appearAnim
                        NumberAnimation {
                            target: materialShape
                            properties: "opacity"
                            to: 1
                            duration: 50
                            easing.type: Appearance.animation.elementMoveFast.type
                            easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
                        }
                        NumberAnimation {
                            target: materialShape
                            properties: "scale"
                            to: 1
                            duration: 200
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial
                        }
                        NumberAnimation {
                            target: materialShape
                            properties: "implicitSize"
                            to: 18
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial
                        }
                        ColorAnimation {
                            target: materialShape
                            properties: "color"
                            from: Appearance.colors.colPrimary
                            to: Appearance.colors.colOnLayer1
                            duration: 1000
                            easing.type: Appearance.animation.elementMoveFast.type
                            easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
                        }
                    }
                }
            }
        }
    }
}
