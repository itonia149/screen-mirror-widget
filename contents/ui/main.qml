import QtQuick

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property bool busy: false
    property string message: ""
    property string lastError: ""
    property var pendingCommands: ({})

    readonly property string helperPath: urlToLocalPath(Qt.resolvedUrl("../scripts/screen-mirror-helper"))

    Plasmoid.icon: "video-display"
    Plasmoid.status: devicesModel.count > 0 ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus

    ListModel {
        id: devicesModel
    }

    compactRepresentation: CompactRepresentation {
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        deviceListModel: devicesModel
        busy: root.busy
        message: root.message
        lastError: root.lastError

        onRefreshRequested: root.refreshDevices()
        onLaunchRequested: function(serial, displayId, mode) {
            root.launchDevice(serial, displayId, mode);
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refreshDevices()
    }

    PlasmaCore.Action {
        id: refreshAction

        text: i18n("Refresh Devices")
        icon.name: "view-refresh"
        onTriggered: root.refreshDevices()
    }

    Plasma5Support.DataSource {
        id: executable

        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            var kind = root.pendingCommands[sourceName] || "";
            delete root.pendingCommands[sourceName];
            disconnectSource(sourceName);

            var stdout = String(data.stdout || data["stdout"] || "");
            var stderr = String(data.stderr || data["stderr"] || "");

            if (kind === "list") {
                root.handleDeviceList(stdout, stderr);
            } else if (kind === "launch") {
                root.handleLaunch(stdout, stderr);
            }
        }
    }

    Component.onCompleted: {
        Plasmoid.setInternalAction("refresh", refreshAction);
    }

    function refreshDevices() {
        root.busy = true;
        root.lastError = "";
        root.runCommand(root.shellQuote(root.helperPath) + " list", "list");
    }

    function launchDevice(serial, displayId, mode) {
        var command = root.shellQuote(root.helperPath) + " launch " + root.shellQuote(serial);

        if (displayId && String(displayId).length > 0) {
            command += " --display-id " + root.shellQuote(displayId);
        }

        if (mode === "fullscreen") {
            command += " --fullscreen";
        } else if (mode === "screen-off") {
            command += " --turn-screen-off";
        }

        root.message = "";
        root.lastError = "";
        root.runCommand(command, "launch");
        root.expanded = false;
    }

    function runCommand(command, kind) {
        root.pendingCommands[command] = kind;
        executable.connectSource(command);
    }

    function handleDeviceList(stdout, stderr) {
        root.busy = false;

        var payload = root.parsePayload(stdout);
        if (!payload || !payload.ok) {
            devicesModel.clear();
            root.lastError = payload && payload.error ? payload.error : (stderr || i18n("Unable to read adb devices"));
            return;
        }

        devicesModel.clear();
        for (var index = 0; index < payload.devices.length; index += 1) {
            devicesModel.append(payload.devices[index]);
        }

        if (payload.tools && !payload.tools.scrcpy) {
            root.message = i18n("scrcpy was not found in PATH");
        } else if (payload.displayCount && payload.physicalDeviceCount && payload.displayCount !== payload.physicalDeviceCount) {
            root.message = i18n("%1 screens on %2 devices", payload.displayCount, payload.physicalDeviceCount);
        } else {
            root.message = devicesModel.count === 1 ? i18n("1 device") : i18n("%1 devices", devicesModel.count);
        }
    }

    function handleLaunch(stdout, stderr) {
        var payload = root.parsePayload(stdout);
        if (!payload || !payload.ok) {
            root.lastError = payload && payload.error ? payload.error : (stderr || i18n("Unable to start scrcpy"));
            return;
        }

        root.message = i18n("Started scrcpy");
    }

    function parsePayload(stdout) {
        try {
            return JSON.parse(stdout);
        } catch (error) {
            return null;
        }
    }

    function shellQuote(value) {
        return "'" + String(value).replace(/'/g, "'\"'\"'") + "'";
    }

    function urlToLocalPath(url) {
        var text = String(url);
        if (text.indexOf("file://") === 0) {
            text = text.substring(7);
        }
        return decodeURIComponent(text);
    }
}
