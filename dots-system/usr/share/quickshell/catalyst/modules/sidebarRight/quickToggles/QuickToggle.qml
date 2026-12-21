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

    // Toggle type -> model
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
        "powerProfile": powerProfileModel,
        "screenSnip": screenSnipModel
    })

    // When a toggle in the middle of a row is added or removed, ScriptModel can hand the
    // following buttons a different entry instead of recreating them, so the model has to
    // follow the type. Otherwise those buttons keep showing their previous toggle's icon.
    readonly property string toggleType: modelData.type
    onToggleTypeChanged: updateToggleModel()
    Component.onCompleted: updateToggleModel()

    property string loadedType: ""
    function updateToggleModel() {
        if (toggleType === loadedType) return;
        loadedType = toggleType;
        const previousModel = toggleModel;
        toggleModel = modelComponents[toggleType]?.createObject(root) ?? null;
        previousModel?.destroy();
    }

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
    Component { id: powerProfileModel; PowerProfilesToggle {} }
    Component { id: screenSnipModel; ScreenSnipToggle {} }
}
