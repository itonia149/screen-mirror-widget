import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras

PlasmaExtras.Representation {
    id: root

    property var deviceListModel
    property bool busy: false
    property string message: ""
    property string lastError: ""

    signal refreshRequested()
    signal launchRequested(string serial, string displayId, string mode)

    collapseMarginsHint: true
    implicitWidth: Kirigami.Units.gridUnit * 24
    implicitHeight: Kirigami.Units.gridUnit * 28

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: "video-display"
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }

            PlasmaExtras.Heading {
                text: i18n("Screen Mirror")
                level: 3
                Layout.fillWidth: true
                elide: Text.ElideRight
            }

            PlasmaComponents3.BusyIndicator {
                running: root.busy
                visible: running
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            }

            PlasmaComponents3.ToolButton {
                icon.name: "view-refresh"
                enabled: !root.busy
                display: QQC2.AbstractButton.IconOnly
                onClicked: root.refreshRequested()

                QQC2.ToolTip.text: i18n("Refresh")
                QQC2.ToolTip.visible: hovered
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            PlasmaComponents3.ScrollView {
                anchors.fill: parent
                visible: devicesView.count > 0

                contentItem: ListView {
                    id: devicesView

                    clip: true
                    model: root.deviceListModel
                    spacing: Kirigami.Units.smallSpacing

                    delegate: PlasmaComponents3.ItemDelegate {
                        id: delegate

                        required property string serial
                        required property string displayId
                        required property string label
                        required property string subtitle
                        required property string state
                        required property bool hasMultipleDisplays

                        width: ListView.view.width
                        enabled: state === "device"
                        onClicked: root.launchRequested(serial, displayId, "default")

                        contentItem: RowLayout {
                            spacing: Kirigami.Units.smallSpacing

                            Kirigami.Icon {
                                source: delegate.hasMultipleDisplays ? "video-display" : "phone"
                                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                                opacity: delegate.enabled ? 1 : 0.55
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                PlasmaComponents3.Label {
                                    text: delegate.label
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    font.weight: Font.DemiBold
                                }

                                PlasmaComponents3.Label {
                                    text: delegate.subtitle
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    color: Kirigami.Theme.disabledTextColor
                                    font: Kirigami.Theme.smallFont
                                }
                            }

                            PlasmaComponents3.ToolButton {
                                icon.name: "media-playback-start"
                                enabled: delegate.enabled
                                display: QQC2.AbstractButton.IconOnly
                                onClicked: root.launchRequested(delegate.serial, delegate.displayId, "default")

                                QQC2.ToolTip.text: i18n("Start scrcpy")
                                QQC2.ToolTip.visible: hovered
                            }

                            PlasmaComponents3.ToolButton {
                                icon.name: "view-fullscreen"
                                enabled: delegate.enabled
                                display: QQC2.AbstractButton.IconOnly
                                onClicked: root.launchRequested(delegate.serial, delegate.displayId, "fullscreen")

                                QQC2.ToolTip.text: i18n("Start fullscreen")
                                QQC2.ToolTip.visible: hovered
                            }

                            PlasmaComponents3.ToolButton {
                                icon.name: "display-brightness-low"
                                enabled: delegate.enabled
                                display: QQC2.AbstractButton.IconOnly
                                onClicked: root.launchRequested(delegate.serial, delegate.displayId, "screen-off")

                                QQC2.ToolTip.text: i18n("Start and turn device screen off")
                                QQC2.ToolTip.visible: hovered
                            }
                        }
                    }
                }
            }

            PlasmaExtras.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.gridUnit * 2
                visible: devicesView.count === 0
                iconName: root.lastError.length > 0 ? "dialog-error" : "phone"
                text: root.busy ? i18n("Checking devices") : (root.lastError.length > 0 ? root.lastError : i18n("No devices"))
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            visible: text.length > 0
            text: root.lastError.length > 0 ? root.lastError : root.message
            color: root.lastError.length > 0 ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
            font: Kirigami.Theme.smallFont
            elide: Text.ElideRight
        }
    }
}
