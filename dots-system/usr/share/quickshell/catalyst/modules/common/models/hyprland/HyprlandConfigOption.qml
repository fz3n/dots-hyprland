pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import qs.services
import "../"

NestableObject {
    id: root

    required property string key
    property bool fetching: false
    property bool set
    property var value

    Component.onCompleted: fetch()

    Connections {
        target: HyprlandConfig
        function onReloaded() {
            root.fetch();
        }
    }

    function fetch() {
        root.fetching = true;
        HyprlandIpc.requestJson(`getoption ${root.key}`, obj => {
            root.fetching = false;
            // null for "no such option" and failed requests
            if (!obj) {
                console.log(`[HyprlandConfigOption] Could not fetch option "${root.key}"`);
                return;
            }
            // The value is returned as "<data type>": <value>. It's the only field
            // that isn't always in the same key, so it's the else branch.
            for (const key in obj) {
                if (key == "option")
                    continue;
                else if (key == "set")
                    root.set = obj[key];
                else
                    root.value = obj[key];
            }
        });
    }

    function setValue(newValue) {
        HyprlandConfig.set(root.key, newValue)
    }

    function reset() {
        HyprlandConfig.reset(root.key)
    }
}
