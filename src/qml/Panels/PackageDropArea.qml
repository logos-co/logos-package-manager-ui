import QtQuick

import Logos.Theme
import Logos.Controls
import Logos.Icons

// A package dragged from the file manager onto the Package Manager (#130):
// "Drop to install" while one .lgx on this computer hovers, or why not;
// dropped, it is packageDropped, for the same install as Install Local
// Package's picker. Anything else, more than one file, a drop offering no
// copy or one landing while disabled is refused, and nothing installs.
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
        if (d.take(drop.urls, drop.supportedActions))
            drop.accept(Qt.CopyAction)
        else
            drop.accepted = false
    }

    property QtObject d: QtObject {
        id: d

        // The files hovering, as the drag carries them.
        property var urls: []
        readonly property string refusal: refusalFor(urls)

        // "" for one .lgx on this computer, else why it can't be installed.
        // On this computer is file:/// with no second slash or backslash,
        // plain or encoded (on Windows that is a server's path, opened with
        // the user's login), and no query or fragment. Drive paths
        // (file:///C:/...) pass. The backend checks again; this keeps the
        // overlay honest.
        function refusalFor(urls) {
            if (urls.length > 1)
                return qsTr("Drop one package at a time.")
            const url = urls.length === 1 ? urls[0].toString() : ""
            if (!/\.lgx([?#]|$)/i.test(url))
                return qsTr("Only .lgx packages can be installed.")
            if (!/^file:\/\/\/(?![\/\\]|%5c|%2f)[^?#]*\.lgx$/i.test(url))
                return qsTr("Copy the package to this computer first.")
            return ""
        }

        // What a drop does. True if a package was taken: not while the list
        // loads (a reload can start mid-drag), and only as a copy, since
        // without Copy on offer accept() takes the source's action.
        function take(urls, actions) {
            if (!root.enabled || !(actions & Qt.CopyAction))
                return false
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
