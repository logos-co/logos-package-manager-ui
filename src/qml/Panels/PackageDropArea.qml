import QtQuick

import Logos.Theme
import Logos.Controls
import Logos.Icons

// A package dragged from the file manager onto the Package Manager (#130):
// "Drop to install" while one .lgx hovers, or why not; dropped, it is
// packageDropped, for the same install as Install Local Package's picker.
// Anything else, or more than one file, is refused with the reason, and
// nothing installs.
DropArea {
    id: root
    objectName: "pmui.dropArea"

    signal packageDropped(url fileUrl)
    signal refused(string reason)

    keys: ["text/uri-list"]

    onEntered: function (drag) {
        d.urls = drag.urls
    }
    onExited: d.urls = []
    onDropped: function (drop) {
        d.urls = []
        // Copied, never moved: the file manager keeps its file.
        if (d.take(drop.urls))
            drop.accept(Qt.CopyAction)
        else
            drop.accepted = false
    }

    property QtObject d: QtObject {
        id: d

        // The files hovering, as the drag carries them.
        property var urls: []
        readonly property string refusal: refusalFor(urls)

        // "" for one .lgx, else why it can't be installed.
        function refusalFor(urls) {
            if (urls.length > 1)
                return qsTr("Drop one package at a time.")
            if (urls.length === 0 || !/\.lgx$/i.test(urls[0].toString()))
                return qsTr("Only .lgx packages can be installed.")
            return ""
        }

        // What a drop does. True if a package was taken.
        function take(urls) {
            const reason = refusalFor(urls)
            if (reason.length > 0) {
                root.refused(reason)
                return false
            }
            root.packageDropped(urls[0])
            return true
        }
    }

    Rectangle {
        objectName: "pmui.dropOverlay"
        anchors.fill: parent
        visible: root.containsDrag
        color: Theme.colors.getColor(Theme.palette.background, 0.9)
        radius: Theme.spacing.radiusXlarge
        border.width: Theme.size.borderWidth
        border.color: d.refusal.length > 0 ? Theme.palette.error : Theme.palette.primary

        LogosStateView {
            objectName: "pmui.dropOverlay.state"
            anchors.fill: parent
            kind: d.refusal.length > 0 ? LogosStateView.Error : LogosStateView.Empty
            iconSource: d.refusal.length > 0 ? LogosIcons.warning : LogosIcons.install
            title: d.refusal.length > 0 ? d.refusal : qsTr("Drop to install")
        }
    }
}
