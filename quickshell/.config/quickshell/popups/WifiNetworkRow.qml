import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.common
import qs.services

Rectangle {
    id: root

    required property WifiNetwork modelData
    required property var popup

    readonly property bool expanded: popup.expandedNetwork === modelData

    // "input", "connecting", "error" oder "setup"
    property string phase: "input"
    property string errorText: ""
    property string password: ""

    // Ein fehlgeschlagener Erstversuch hinterlässt in NetworkManager ein Profil mit falschem Passwort.
    property bool createdProfile: false

    function expand(newPhase: string, error: string) {
        phase = newPhase;
        errorText = error;
        popup.expandedNetwork = modelData;
    }

    function activate() {
        if (modelData.stateChanging)
            return;

        if (modelData.known || NetworkService.isOpen(modelData))
            modelData.connect();
        else
            expand(NetworkService.isPsk(modelData) ? "input" : "setup", "");
    }

    function editPassword(text: string) {
        password = text;
        if (phase === "error") {
            phase = "input";
            errorText = "";
        }
    }

    function submit() {
        if (password === "" || phase === "connecting")
            return;

        createdProfile = createdProfile || !modelData.known;
        phase = "connecting";
        errorText = "";
        modelData.connectWithPsk(password);
    }

    function cancel() {
        if (phase === "connecting")
            modelData.disconnect();
        popup.expandedNetwork = null;
    }

    function removeFailedProfile() {
        if (createdProfile && !modelData.connected)
            modelData.forget();
        createdProfile = false;
    }

    onExpandedChanged: {
        if (expanded)
            return;

        removeFailedProfile();
        password = "";
        errorText = "";
        phase = "input";
    }

    Component.onDestruction: {
        if (phase === "error")
            removeFailedProfile();
    }

    Connections {
        target: root.modelData

        function onConnectionFailed(reason) {
            const wrongSecret = reason === ConnectionFailReason.NoSecrets;

            if (wrongSecret && NetworkService.isPsk(root.modelData))
                root.expand(root.phase === "connecting" ? "error" : "input", root.phase === "connecting" ? "Falsches Passwort" : "");
            else if (wrongSecret)
                root.expand("setup", "");
            else if (root.phase === "connecting")
                root.expand("error", "Verbindung fehlgeschlagen");
        }
    }

    Layout.fillWidth: true
    implicitHeight: expanded ? content.implicitHeight + 20 : 36
    radius: 6
    color: expanded || mouse.containsMouse ? Theme.surface : "transparent"

    ColumnLayout {
        id: content

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: 10
            rightMargin: 10
            topMargin: root.expanded ? 10 : 0
        }
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: root.expanded ? 16 : 36
            spacing: 10

            Icon {
                name: NetworkService.signalIcon(root.modelData)
                color: root.expanded ? Theme.text : Theme.muted
            }

            ThemedText {
                Layout.fillWidth: true
                text: root.modelData.name
                font.pixelSize: 12
                font.weight: root.expanded ? Font.Bold : Font.Normal
                elide: Text.ElideRight
            }

            Spinner {
                color: Theme.muted
                visible: root.modelData.stateChanging && !root.expanded
            }

            Icon {
                name: "lock"
                size: 13
                color: Theme.muted
                visible: !NetworkService.isOpen(root.modelData) && !(root.modelData.stateChanging && !root.expanded)
            }
        }

        Loader {
            Layout.fillWidth: true
            active: root.expanded
            visible: active
            sourceComponent: root.phase === "setup" ? setupForm : passwordForm
        }
    }

    Component {
        id: passwordForm

        WifiPasswordForm {
            row: root
        }
    }

    Component {
        id: setupForm

        WifiSetupForm {
            row: root
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: !root.expanded
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activate()
    }
}
