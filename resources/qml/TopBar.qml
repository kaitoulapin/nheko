// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import im.nheko
import "./delegates"

Pane {
    id: topBar

    property string avatarUrl: room ? room.roomAvatarUrl : ""
    property string directChatOtherUserId: room ? room.directChatOtherUserId : ""
    property bool isDirect: room ? room.isDirect : false
    property bool isEncrypted: room ? room.isEncrypted : false
    property string roomId: room ? room.roomId : ""
    property string roomName: room ? room.roomName : qsTr("No room selected")
    property string roomTopic: room ? room.roomTopic : ""
    property bool searchHasFocus: searchField.focus && searchField.enabled
    property string searchString: ""
    property bool showBackButton: false
    property alias filterNotifications: notificationAction.checked
    property int trustlevel: room ? room.trustlevel : Crypto.Unverified

    readonly property bool compact: width < 520
    readonly property bool actionsInMenu: width < 320

    Layout.fillWidth: true
    topPadding: compact ? 10 : 16
    bottomPadding: topPadding
    leftPadding: actionsInMenu ? Nheko.paddingSmall : (compact ? Nheko.paddingMedium : Nheko.paddingLarge + Nheko.paddingSmall)
    rightPadding: leftPadding
    z: 3

    component HeaderButton: AbstractButton {
        id: action

        required property string glyph
        readonly property bool emphasized: checked || down || hovered

        implicitWidth: topBar.actionsInMenu ? 30 : 34
        implicitHeight: 34
        focusPolicy: Qt.TabFocus
        hoverEnabled: true
        Accessible.name: text
        Accessible.checkable: checkable
        Accessible.checked: checked
        ToolTip.text: text
        ToolTip.delay: Nheko.tooltipDelay
        ToolTip.visible: hovered

        background: Rectangle {
            radius: 8
            color: action.emphasized ? Nheko.theme.selection : "transparent"
            border.width: action.visualFocus ? 2 : 0
            border.color: action.emphasized ? Nheko.theme.onSelection : Nheko.theme.focusRing
        }
        contentItem: Item {
            Image {
                anchors.centerIn: parent
                sourceSize.width: 19
                sourceSize.height: 19
                source: "image://colorimage/" + action.glyph + "?" + (action.emphasized ? Nheko.theme.onSelection : Nheko.theme.mutedText)
            }
        }
        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }

    Action {
        id: notificationAction

        text: qsTr("Show only notifications")
        checkable: true
    }
    Action {
        id: pinAction

        text: qsTr("Show or hide pinned messages")
        checkable: true
        checked: !Settings.hiddenPins.includes(topBar.roomId)

        onTriggered: {
            const pins = Settings.hiddenPins.slice();
            const index = pins.indexOf(topBar.roomId);
            if (index < 0)
                pins.push(topBar.roomId);
            else
                pins.splice(index, 1);
            Settings.hiddenPins = pins;
        }
    }
    Action {
        id: searchAction

        text: qsTr("Search this room")
        checkable: true

        onCheckedChanged: {
            if (searchAction.checked) {
                searchField.forceActiveFocus();
            } else {
                searchField.clear();
                topBar.searchString = "";
            }
        }
    }

    background: Rectangle {
        color: palette.base
    }
    contentItem: ColumnLayout {
        spacing: Nheko.paddingMedium

        RowLayout {
            Layout.fillWidth: true
            spacing: topBar.compact ? 2 : Nheko.paddingSmall

            HeaderButton {
                text: qsTr("Back to room list")
                glyph: ":/icons/icons/ui/angle-arrow-left.svg"
                visible: topBar.showBackButton

                onClicked: Rooms.resetCurrentRoom()
            }
            Item {
                id: identity

                Layout.fillWidth: true
                Layout.minimumWidth: 0
                implicitHeight: identityRow.implicitHeight
                clip: true

                RowLayout {
                    id: identityRow

                    anchors.fill: parent
                    spacing: topBar.compact ? Nheko.paddingMedium : 12

                    Avatar {
                        displayName: room ? room.plainRoomName : topBar.roomName
                        enabled: false
                        visible: topBar.width >= 240
                        implicitWidth: topBar.compact ? 34 : 44
                        implicitHeight: implicitWidth
                        roomid: topBar.roomId
                        url: topBar.avatarUrl.replace("mxc://", "image://MxcImage/")
                        userid: topBar.isDirect ? topBar.directChatOtherUserId : ""
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 2

                        RowLayout {
                            id: communityRow

                            readonly property var space: Settings.groupView && room ? room.parentSpace : null

                            Layout.fillWidth: true
                            spacing: Nheko.paddingSmall
                            visible: !!space && space.isLoaded && ("space:" + space.roomid !== Communities.currentTagId)

                            Avatar {
                                displayName: communityRow.space?.roomName ?? ""
                                enabled: false
                                implicitHeight: fontMetrics.lineSpacing
                                implicitWidth: implicitHeight
                                roomid: communityRow.space?.roomid ?? ""
                                url: (communityRow.space?.roomAvatarUrl ?? "").replace("mxc://", "image://MxcImage/")
                            }
                            Label {
                                Layout.fillWidth: true
                                color: Nheko.theme.mutedText
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                text: qsTr("In %1").arg(communityRow.space?.roomName ?? "")
                                textFormat: Text.StyledText
                            }
                        }
                        Label {
                            Layout.fillWidth: true
                            color: palette.text
                            elide: Text.ElideRight
                            font.weight: Font.DemiBold
                            font.pointSize: fontMetrics.font.pointSize * (topBar.compact ? 1.15 : 1.4)
                            maximumLineCount: 1
                            text: topBar.roomName
                            textFormat: Text.StyledText
                        }
                        Label {
                            id: roomTopicC

                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            color: Nheko.theme.mutedText
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            textFormat: Text.StyledText
                            text: topBar.roomTopic
                            visible: text.length > 0
                        }
                    }
                }
                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    gesturePolicy: TapHandler.ReleaseWithinBounds

                    onSingleTapped: (eventPoint) => {
                        if (!room)
                            return;
                        const p = eventPoint.position;
                        if (communityRow.visible && communityRow.contains(communityRow.mapFromItem(identity, p))) {
                            if (!Communities.trySwitchToSpace(communityRow.space.roomid))
                                communityRow.space.promptJoin();
                            return;
                        }
                        const topicPos = roomTopicC.mapFromItem(identity, p);
                        const link = roomTopicC.visible && roomTopicC.contains(topicPos) && roomTopicC.linkAt(topicPos.x, topicPos.y);
                        if (link)
                            Nheko.openLink(link);
                        else
                            TimelineManager.openRoomSettings(room.roomId);
                    }
                }
            }
            HeaderButton {
                action: notificationAction
                glyph: ":/icons/icons/ui/alert.svg"
                visible: !topBar.compact
            }
            HeaderButton {
                action: pinAction
                glyph: checked ? ":/icons/icons/ui/pin.svg" : ":/icons/icons/ui/pin-off.svg"
                visible: !topBar.actionsInMenu && !!room && room.pinnedMessages.length > 0
            }
            AbstractButton {
                id: memberButton

                readonly property bool emphasized: hovered || down

                implicitHeight: 34
                implicitWidth: members.implicitWidth + (topBar.actionsInMenu ? 10 : (topBar.compact ? 14 : 20))
                Accessible.name: qsTr("Members")
                Accessible.description: ToolTip.text
                visible: !topBar.actionsInMenu || topBar.isEncrypted
                focusPolicy: Qt.TabFocus
                hoverEnabled: true
                ToolTip.delay: Nheko.tooltipDelay
                ToolTip.visible: hovered || visualFocus
                ToolTip.text: {
                    if (!topBar.isEncrypted)
                        return qsTr("Show room members.");
                    switch (topBar.trustlevel) {
                    case Crypto.Verified:
                        return qsTr("This room contains only verified devices.");
                    case Crypto.TOFU:
                        return qsTr("This room contains verified devices and devices which have never changed their master key.");
                    default:
                        return qsTr("This room contains unverified devices!");
                    }
                }

                background: Rectangle {
                    radius: 8
                    color: memberButton.emphasized ? Nheko.theme.selection : "transparent"
                    border.width: memberButton.visualFocus ? 2 : 1
                    border.color: memberButton.visualFocus ? (memberButton.emphasized ? Nheko.theme.onSelection : Nheko.theme.focusRing) : Nheko.theme.separator
                }
                contentItem: Item {
                    RowLayout {
                        id: members

                        anchors.centerIn: parent
                        spacing: Nheko.paddingSmall

                        EncryptionIndicator {
                            Layout.preferredWidth: 18
                            Layout.preferredHeight: 18
                            sourceSize.width: 18
                            sourceSize.height: 18
                            ToolTip.visible: false
                            enabled: false
                            encrypted: topBar.isEncrypted
                            trust: topBar.trustlevel
                            hovered: memberButton.emphasized
                            unencryptedColor: Nheko.theme.mutedText
                            unencryptedHoverColor: Nheko.theme.onSelection
                            unencryptedIcon: ":/icons/icons/ui/people.svg"
                        }
                        Label {
                            color: memberButton.emphasized ? Nheko.theme.onSelection : Nheko.theme.mutedText
                            font.weight: Font.Medium
                            text: room ? room.roomMemberCount : ""
                            visible: !topBar.compact
                        }
                    }
                }
                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }

                onClicked: TimelineManager.openRoomMembers(room)
            }
            HeaderButton {
                action: searchAction
                glyph: ":/icons/icons/ui/search.svg"
                visible: !!room && !topBar.actionsInMenu
            }
            HeaderButton {
                id: roomOptionsButton

                text: qsTr("Room options")
                glyph: ":/icons/icons/ui/options.svg"
                visible: !!room

                onClicked: roomOptionsMenu.popup(roomOptionsButton)

                Menu {
                    id: roomOptionsMenu

                    Component.onCompleted: {
                        if (roomOptionsMenu.popupType != undefined) {
                            roomOptionsMenu.popupType = 2; // Popup.Native with fallback on older Qt (<6.8.0)
                        }
                    }

                    MenuItem {
                        action: searchAction
                        visible: topBar.actionsInMenu
                        enabled: visible
                        height: visible ? implicitHeight : 0
                    }
                    MenuItem {
                        action: pinAction
                        visible: topBar.actionsInMenu && !!room && room.pinnedMessages.length > 0
                        enabled: visible
                        height: visible ? implicitHeight : 0
                    }
                    MenuItem {
                        action: notificationAction
                        visible: topBar.compact
                        enabled: visible
                        height: visible ? implicitHeight : 0
                    }
                    MenuItem {
                        text: qsTr("Invite users")
                        enabled: room ? room.permissions.canInvite() : false

                        onTriggered: TimelineManager.openInviteUsers(roomId)
                    }
                    MenuItem {
                        text: qsTr("Members")

                        onTriggered: TimelineManager.openRoomMembers(room)
                    }
                    MenuItem {
                        text: qsTr("Leave room")

                        onTriggered: TimelineManager.openLeaveRoomDialog(roomId)
                    }
                    MenuItem {
                        text: qsTr("Settings")

                        onTriggered: TimelineManager.openRoomSettings(roomId)
                    }
                }
            }
        }
        ScrollView {
            id: pinnedMessages

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, Nheko.avatarSize * 4)
            ScrollBar.horizontal.visible: false
            clip: true
            visible: !!room && room.pinnedMessages.length > 0 && !Settings.hiddenPins.includes(roomId)
            contentWidth: availableWidth

            ListView {
                model: room ? room.pinnedMessages : undefined
                spacing: Nheko.paddingSmall

                delegate: RowLayout {
                    required property string modelData

                    height: implicitHeight
                    width: ListView.view.width

                    Reply {
                        id: reply

                        property var e: room ? room.getDump(modelData, "pins") : {}

                        maxWidth: pinnedMessages.width - 16
                        eventId: e.eventId ?? ""
                        userColor: TimelineManager.userColor(e.userId, palette.window)

                        Connections {
                            function onPinnedMessagesChanged() {
                                reply.e = room.getDump(modelData, "pins");
                            }

                            target: room
                        }
                    }
                    ImageButton {
                        id: deletePinButton

                        Layout.alignment: Qt.AlignTop | Qt.AlignRight
                        Layout.preferredHeight: 16
                        Layout.preferredWidth: 16
                        ToolTip.text: qsTr("Unpin")
                        ToolTip.visible: hovered
                        hoverEnabled: true
                        image: ":/icons/icons/ui/dismiss.svg"
                        visible: room.permissions.canChange(MtxEvent.PinnedEvents)

                        onClicked: room.unpin(modelData)
                    }
                }
            }
        }
        ScrollView {
            id: widgets

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, Nheko.avatarSize * 1.5)
            ScrollBar.horizontal.visible: false
            clip: true
            visible: !!room && room.widgetLinks.length > 0 && !Settings.hiddenWidgets.includes(roomId)
            contentWidth: availableWidth

            ListView {
                model: room ? room.widgetLinks : undefined
                spacing: Nheko.paddingSmall

                delegate: MatrixText {
                    width: widgets.width
                    required property var modelData

                    color: palette.text
                    text: modelData
                }
            }
        }
        MatrixTextField {
            id: searchField

            Layout.fillWidth: true
            enabled: visible
            hasClear: true
            placeholderText: qsTr("Enter search query")
            visible: searchAction.checked

            onAccepted: topBar.searchString = text
        }
    }

    onRoomIdChanged: {
        searchString = "";
        searchAction.checked = false;
        searchField.text = "";
        filterNotifications = false;
    }

    // HACK: https://bugreports.qt.io/browse/QTBUG-83972, qtwayland cannot auto hide menu
    Connections {
        function onHideMenu() {
            roomOptionsMenu.close();
        }

        target: MainWindow
    }
    Shortcut {
        sequences: [StandardKey.Find]

        onActivated: searchAction.trigger()
    }
}
