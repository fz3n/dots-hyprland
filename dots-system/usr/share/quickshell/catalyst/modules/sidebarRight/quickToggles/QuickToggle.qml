pragma ComponentBehavior: Bound
import qs.modules.common.models.quickToggles
import QtQuick

// One quick toggle, built from a { type, size } entry of
// Config.options.sidebar.quickToggles.android.toggles.
QuickToggleButton {
    id: root

    required property int index
    required property var modelData
    required property int startingIndex

    buttonIndex: startingIndex + index
    buttonData: modelData
    expandedSize: modelData.size > 1
    cellSize: modelData.size

    // Toggle type -> model. The type of a delegate never changes (the model keys on it),
    // so the model is created once.
    readonly property var modelComponents: ({
        "audio": audioModel,
        "bluetooth": bluetoothModel,
        "colorPicker": colorPickerModel,
        "darkMode": darkModeModel,
        "easyEffects": easyEffectsModel,
        "gameMode": gameModeModel,
        "idleInhibitor": idleInhibitorModel,
        "mic": micModel,
        "network": networkModel,
        "nightLight": nightLightModel,
        "notifications": notificationsModel,
        "onScreenKeyboard": onScreenKeyboardModel,
        "powerProfile": powerProfileModel,
        "screenSnip": screenSnipModel
    })
    Component.onCompleted: toggleModel = modelComponents[modelData.type]?.createObject(root) ?? null

    Component { id: audioModel; AudioToggle {} }
    Component { id: bluetoothModel; BluetoothToggle {} }
    Component { id: colorPickerModel; ColorPickerToggle {} }
    Component { id: darkModeModel; DarkModeToggle {} }
    Component { id: easyEffectsModel; EasyEffectsToggle {} }
    Component { id: gameModeModel; GameModeToggle {} }
    Component { id: idleInhibitorModel; IdleInhibitorToggle {} }
    Component { id: micModel; MicToggle {} }
    Component { id: networkModel; NetworkToggle {} }
    Component { id: nightLightModel; NightLightToggle {} }
    Component { id: notificationsModel; NotificationToggle {} }
    Component { id: onScreenKeyboardModel; OnScreenKeyboardToggle {} }
    Component { id: powerProfileModel; PowerProfilesToggle {} }
    Component { id: screenSnipModel; ScreenSnipToggle {} }
}
