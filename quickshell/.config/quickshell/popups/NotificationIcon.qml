import QtQuick
import Quickshell
import qs.common

// Kachel mit dem echten App-Icon, falls vorhanden.
Rectangle {
    id: root

    required property var entry
    property int iconSize: 16

    readonly property string iconSource: {
        const icon = entry.notification?.appIcon ?? "";
        if (icon.startsWith("/"))
            return `file://${icon}`;
        if (icon.startsWith("file:"))
            return icon;
        const themed = icon === "" ? "" : Quickshell.iconPath(icon, true);
        return themed !== "" ? themed : entry.notification?.image ?? "";
    }

    color: Theme.surface

    Image {
        id: picture

        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        sourceSize: Qt.size(root.iconSize, root.iconSize)
        fillMode: Image.PreserveAspectFit
        source: root.entry.critical ? "" : root.iconSource
        visible: status === Image.Ready
    }

    Icon {
        anchors.centerIn: parent
        name: root.entry.critical ? "triangle-alert" : "message-square"
        size: root.iconSize
        color: root.entry.critical ? Theme.accent : Theme.text
        visible: !picture.visible
    }
}
