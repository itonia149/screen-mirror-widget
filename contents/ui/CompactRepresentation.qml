import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Item {
    id: root

    required property PlasmoidItem plasmoidItem

    implicitWidth: Kirigami.Units.iconSizes.smallMedium
    implicitHeight: Kirigami.Units.iconSizes.smallMedium

    MouseArea {
        anchors.fill: parent
        onClicked: root.plasmoidItem.expanded = !root.plasmoidItem.expanded
    }

    Kirigami.Icon {
        anchors.fill: parent
        source: Plasmoid.icon
    }

    QQC2.ToolTip.text: i18n("Screen Mirror")
    QQC2.ToolTip.visible: hoverHandler.hovered

    HoverHandler {
        id: hoverHandler
    }
}
