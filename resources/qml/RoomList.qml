// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

import "./components"
import "./dialogs"
import "./ui"
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import im.nheko

Page {
    id: roomPage

    property int avatarSize: Math.ceil(fontMetrics.lineSpacing * 2.2)
    property bool collapsed: false
    readonly property int sideInset: Nheko.paddingMedium * 2

    background: Rectangle {
        color: Nheko.theme.sidebar
    }

    SystemPalette {
        id: roomPalette
    }

    component SidebarButton: AbstractButton {
        id: actionButton

        required property string iconName
        property bool accented: false
        readonly property bool activeSurface: hovered || down
        readonly property color foreground: accented ? roomPalette.highlightedText : (activeSurface ? Nheko.theme.onSelection : Nheko.theme.mutedText)

        Layout.preferredHeight: Math.max(30, fontMetrics.lineSpacing * 1.65)
        Layout.preferredWidth: Layout.preferredHeight
        hoverEnabled: true
        Accessible.name: text
        ToolTip.delay: Nheko.tooltipDelay
        ToolTip.text: text
        ToolTip.visible: hovered

        background: Rectangle {
            color: actionButton.accented ? roomPalette.highlight : (actionButton.activeSurface ? Nheko.theme.selection : "transparent")
            radius: 8
            border.width: actionButton.visualFocus ? 2 : 0
            border.color: actionButton.accented || actionButton.activeSurface ? actionButton.foreground : Nheko.theme.focusRing
        }
        contentItem: Item {
            Image {
                anchors.fill: parent
                anchors.margins: Math.max(0, Math.round((Math.min(parent.width, parent.height) - fontMetrics.lineSpacing * 1.05) / 2))
                fillMode: Image.PreserveAspectFit
                sourceSize.width: width
                sourceSize.height: height
                source: "image://colorimage/:/icons/icons/ui/" + actionButton.iconName + ".svg?" + actionButton.foreground
            }
        }
    }

    footer: ColumnLayout {
        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Nheko.theme.separator
        }
        Pane {
            id: userInfoPanel

            function openUserProfile() {
                Nheko.updateUserProfile();
                var component = Qt.createComponent("qrc:/resources/qml/dialogs/UserProfile.qml");
                if (component.status == Component.Ready) {
                    var userProfile = component.createObject(timelineRoot, {
                            "profile": Nheko.currentUser
                        });
                    userProfile.show();
                    timelineRoot.destroyOnClose(userProfile);
                } else {
                    console.error("Failed to create component: " + component.errorString());
                }
            }

            Layout.alignment: Qt.AlignBottom
            Layout.fillWidth: true
            horizontalPadding: collapsed ? Nheko.paddingMedium : roomPage.sideInset
            verticalPadding: Nheko.paddingMedium * 1.5

            background: Rectangle {
                color: Nheko.theme.sidebar
            }
            contentItem: RowLayout {
                id: userInfoGrid

                property var profile: Nheko.currentUser

                spacing: Nheko.paddingMedium

                Avatar {
                    id: headerAvatar

                    color: roomPalette.alternateBase
                    textColor: roomPalette.text
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: fontMetrics.lineSpacing * 2
                    Layout.preferredWidth: fontMetrics.lineSpacing * 2
                    displayName: userInfoGrid.profile ? userInfoGrid.profile.displayName : ""
                    enabled: false
                    url: (userInfoGrid.profile ? userInfoGrid.profile.avatarUrl : "").replace("mxc://", "image://MxcImage/")
                    userid: userInfoGrid.profile ? userInfoGrid.profile.userid : ""
                }
                ColumnLayout {
                    Layout.alignment: Qt.AlignLeft
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 0
                    visible: !collapsed

                    Label {
                        Layout.fillWidth: true
                        color: roomPalette.text
                        elide: Text.ElideRight
                        font.weight: Font.DemiBold
                        text: userInfoGrid.profile ? userInfoGrid.profile.displayName : ""
                        textFormat: Text.PlainText
                    }
                    Label {
                        Layout.fillWidth: true
                        color: Nheko.theme.mutedText
                        elide: Text.ElideRight
                        font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 0.62)
                        text: userInfoGrid.profile ? userInfoGrid.profile.userid : ""
                        textFormat: Text.PlainText
                    }
                }
                SidebarButton {
                    id: accountMenuButton

                    iconName: "options"
                    text: qsTr("Account menu")
                    visible: !collapsed
                    onClicked: userInfoMenu.popup(accountMenuButton)
                }
            }

            InputDialog {
                id: statusDialog

                prompt: qsTr("Enter your status message:")
                title: qsTr("Status Message")

                text: userInfoGrid.profile ? Presence.userStatus(userInfoGrid.profile.userid) : ""

                onAccepted: function (text) {
                    Nheko.setStatusMessage(text);
                }
            }
            Menu {
                id: userInfoMenu

                MenuItem {
                    text: qsTr("Profile settings")

                    onTriggered: userInfoPanel.openUserProfile()
                }
                MenuItem {
                    text: qsTr("Set status message")

                    onTriggered: statusDialog.show()
                }
                MenuSeparator {
                }

                MenuItem {
                    text: qsTr("User settings")
                    onTriggered: mainWindow.push(userSettingsPage)
                }
                MenuItem {
                    text: qsTr("Logout")
                    onTriggered: Nheko.openLogoutDialog()
                }
                MenuSeparator {
                }
                ButtonGroup {
                    id: onlineStateGroup
                }
                MenuItem {
                    text: qsTr("Automatic online status")
                    ButtonGroup.group: onlineStateGroup
                    checkable: true
                    checked: Settings.presence == Settings.AutomaticPresence
                    onTriggered: if (checked) Settings.presence = Settings.AutomaticPresence
                }
                MenuItem {
                    text: qsTr("Online")
                    ButtonGroup.group: onlineStateGroup
                    checkable: true
                    checked: Settings.presence == Settings.Online
                    onTriggered: if (checked) Settings.presence = Settings.Online
                }
                MenuItem {
                    text: qsTr("Unavailable")
                    ButtonGroup.group: onlineStateGroup
                    checkable: true
                    checked: Settings.presence == Settings.Unavailable
                    onTriggered: if (checked) Settings.presence = Settings.Unavailable
                }
                MenuItem {
                    text: qsTr("Offline")
                    ButtonGroup.group: onlineStateGroup
                    checkable: true
                    checked: Settings.presence == Settings.Offline
                    onTriggered: if (checked) Settings.presence = Settings.Offline
                }
            }
            Item {
                parent: userInfoGrid.parent
                anchors.fill: userInfoGrid
                anchors.rightMargin: collapsed ? 0 : accountMenuButton.width + userInfoGrid.spacing

                TapHandler {
                    acceptedButtons: Qt.LeftButton
                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    margin: -Nheko.paddingSmall

                    onLongPressed: userInfoMenu.popup(userInfoPanel)
                    onSingleTapped: userInfoPanel.openUserProfile()
                }
                TapHandler {
                    acceptedButtons: Qt.RightButton
                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    margin: -Nheko.paddingSmall

                    onSingleTapped: userInfoMenu.popup(userInfoPanel)
                }
            }
        }
    }

    header: ColumnLayout {
        spacing: 0

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: !collapsed
            Layout.leftMargin: collapsed ? Nheko.paddingSmall : roomPage.sideInset
            Layout.rightMargin: Layout.leftMargin
            Layout.topMargin: collapsed ? Nheko.paddingMedium : roomPage.sideInset
            Layout.bottomMargin: Nheko.paddingMedium
            spacing: Nheko.paddingSmall

            Label {
                Layout.fillWidth: true
                color: roomPalette.text
                font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 1.17)
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                text: qsTr("Rooms")
                visible: !collapsed
            }
            SidebarButton {
                iconName: "room-directory"
                text: qsTr("Room directory")
                visible: !collapsed

                onClicked: {
                    var win = roomDirectoryComponent.createObject(timelineRoot);
                    win.show();
                    timelineRoot.destroyOnClose(win);
                }
            }
            SidebarButton {
                id: startChatButton

                Layout.alignment: Qt.AlignHCenter
                accented: true
                iconName: "add-square-button"
                text: qsTr("Start a new chat")
                onClicked: roomJoinCreateMenu.popup(startChatButton)
            }
        }
        AbstractButton {
            id: searchButton

            readonly property bool activeSurface: hovered || down
            readonly property color foreground: activeSurface ? Nheko.theme.onSelection : Nheko.theme.mutedText

            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(32, fontMetrics.lineSpacing * 1.9)
            Layout.leftMargin: collapsed ? Nheko.paddingSmall : roomPage.sideInset
            Layout.rightMargin: Layout.leftMargin
            Layout.bottomMargin: Nheko.paddingMedium
            horizontalPadding: Nheko.paddingMedium
            hoverEnabled: true
            text: qsTr("Search rooms")
            Accessible.name: text
            ToolTip.text: qsTr("Search rooms (Ctrl+K)")
            ToolTip.delay: Nheko.tooltipDelay
            ToolTip.visible: hovered && collapsed

            background: Rectangle {
                color: searchButton.activeSurface ? Nheko.theme.selection : roomPalette.base
                radius: 8
                border.width: searchButton.visualFocus ? 2 : 1
                border.color: searchButton.visualFocus ? (searchButton.activeSurface ? Nheko.theme.onSelection : Nheko.theme.focusRing) : Nheko.theme.separator
            }
            contentItem: RowLayout {
                spacing: Nheko.paddingMedium

                Image {
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    Layout.preferredWidth: fontMetrics.lineSpacing * 0.9
                    Layout.preferredHeight: Layout.preferredWidth
                    sourceSize.width: width
                    sourceSize.height: height
                    source: "image://colorimage/:/icons/icons/ui/search.svg?" + searchButton.foreground
                }
                Label {
                    Layout.fillWidth: true
                    color: searchButton.foreground
                    elide: Text.ElideRight
                    text: searchButton.text
                    visible: !collapsed
                }
                Label {
                    color: searchButton.foreground
                    font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 0.55)
                    text: Qt.platform.os === "osx" ? "⌘ K" : "Ctrl K"
                    visible: !collapsed && searchButton.width > fontMetrics.averageCharacterWidth * 22
                }
            }

            onClicked: timelineRoot.openQuickSwitcher()
        }
        Menu {
            id: roomJoinCreateMenu

            MenuItem {
                text: qsTr("Join a room")

                onTriggered: Nheko.openJoinRoomDialog()
            }
            MenuItem {
                text: qsTr("Create a new room")

                onTriggered: {
                    var createRoom = createRoomComponent.createObject(timelineRoot);
                    createRoom.show();
                    timelineRoot.destroyOnClose(createRoom);
                }
            }
            MenuItem {
                text: qsTr("Start a direct chat")

                onTriggered: {
                    var createDirect = createDirectComponent.createObject(timelineRoot);
                    createDirect.show();
                    timelineRoot.destroyOnClose(createDirect);
                }
            }
            MenuItem {
                text: qsTr("Create a new community")

                onTriggered: {
                    var createRoom = createRoomComponent.createObject(timelineRoot, {
                            "space": true
                        });
                    createRoom.show();
                    timelineRoot.destroyOnClose(createRoom);
                }
            }
        }
        Rectangle {
            id: unverifiedStuffBubble

            Layout.fillWidth: true
            Layout.leftMargin: collapsed ? Nheko.paddingSmall : roomPage.sideInset
            Layout.rightMargin: Layout.leftMargin
            Layout.bottomMargin: Nheko.paddingMedium
            color: Qt.tint(Nheko.theme.sidebar, Qt.rgba(Nheko.theme.orange.r, Nheko.theme.orange.g, Nheko.theme.orange.b, verifyButtonHovered.hovered ? 0.28 : 0.16))
            implicitHeight: unverifiedStuffBubbleContainer.implicitHeight + Nheko.paddingSmall * 2
            radius: 8
            visible: SelfVerificationStatus.status != SelfVerificationStatus.AllVerified
            ToolTip.delay: Nheko.tooltipDelay
            ToolTip.text: explanation.text
            ToolTip.visible: collapsed && verifyButtonHovered.hovered

            RowLayout {
                id: unverifiedStuffBubbleContainer

                anchors.fill: parent
                anchors.margins: Nheko.paddingSmall
                spacing: Nheko.paddingSmall

                Image {
                    Layout.preferredHeight: fontMetrics.lineSpacing
                    Layout.preferredWidth: Layout.preferredHeight
                    sourceSize.height: height
                    sourceSize.width: width
                    source: "image://colorimage/:/icons/icons/ui/shield-filled-exclamation-mark.svg?" + roomPalette.text
                }
                Label {
                    id: explanation

                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    color: roomPalette.text
                    font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 0.63)
                    visible: !collapsed
                    text: {
                        switch (SelfVerificationStatus.status) {
                        case SelfVerificationStatus.NoMasterKey:
                            //: Cross-signing setup has not run yet.
                            return qsTr("Encryption not set up");
                        case SelfVerificationStatus.UnverifiedMasterKey:
                            //: The user just signed in with this device and hasn't verified their master key.
                            return qsTr("Unverified login");
                        case SelfVerificationStatus.UnverifiedDevices:
                            //: There are unverified devices signed in to this account.
                            return qsTr("Please verify your other devices");
                        default:
                            return "";
                        }
                    }
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                }
                ImageButton {
                    id: closeUnverifiedBubble

                    buttonTextColor: roomPalette.text
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    Layout.rightMargin: collapsed ? 0 : Nheko.paddingSmall
                    ToolTip.delay: Nheko.tooltipDelay
                    ToolTip.text: qsTr("Close")
                    ToolTip.visible: closeUnverifiedBubble.hovered
                    Layout.preferredHeight: fontMetrics.lineSpacing * 0.72
                    hoverEnabled: true
                    image: ":/icons/icons/ui/dismiss.svg"
                    Layout.preferredWidth: Layout.preferredHeight

                    onClicked: unverifiedStuffBubble.visible = false
                }
            }
            HoverHandler {
                id: verifyButtonHovered

                acceptedDevices: PointerDevice.Mouse | PointerDevice.Stylus | PointerDevice.TouchPad
                enabled: !closeUnverifiedBubble.hovered
            }
            TapHandler {
                acceptedButtons: Qt.LeftButton
                enabled: !closeUnverifiedBubble.hovered

                onSingleTapped: {
                    if (SelfVerificationStatus.status == SelfVerificationStatus.UnverifiedDevices)
                        SelfVerificationStatus.verifyUnverifiedDevices();
                    else
                        SelfVerificationStatus.statusChanged();
                }
            }
        }
    }

    // HACK: https://bugreports.qt.io/browse/QTBUG-83972, qtwayland cannot auto hide menu
    Connections {
        function onHideMenu() {
            userInfoMenu.close();
            roomContextMenu.close();
        }

        target: MainWindow
    }
    Component {
        id: roomDirectoryComponent

        RoomDirectory {
        }
    }
    Component {
        id: createRoomComponent

        CreateRoom {
        }
    }
    Component {
        id: createDirectComponent

        CreateDirect {
        }
    }
    ListView {
        id: roomlist

        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height
        clip: true
        topMargin: Nheko.paddingSmall
        bottomMargin: Nheko.paddingSmall
        model: Rooms
        boundsBehavior: Flickable.StopAtBounds

        //reuseItems: true
        ScrollBar.vertical: ScrollBar {
            id: scrollbar

            parent: !collapsed && Settings.scrollbarsInRoomlist ? roomlist : null
        }
        delegate: ItemDelegate {
            id: roomItem

            required property string avatarUrl
            readonly property color bubbleBackground: Nheko.theme.selection
            readonly property color bubbleText: Nheko.theme.onSelection
            required property string directChatOtherUserId
            required property bool hasLoudNotification
            required property bool hasUnreadMessages
            required property bool isDirect
            required property bool isInvite
            required property bool isSpace
            required property string lastMessage
            required property int notificationCount
            required property string roomId
            required property string roomName
            required property var tags
            required property string time
            readonly property bool selected: Rooms.currentRoom?.roomId === roomId || Rooms.currentRoomPreview.roomid === roomId
            readonly property color importantText: selected ? Nheko.theme.onSelection : roomPalette.text
            readonly property color unimportantText: selected ? Nheko.theme.onSelection : Nheko.theme.mutedText

            ToolTip.delay: Nheko.tooltipDelay
            ToolTip.text: roomName
            ToolTip.visible: hovered && collapsed
            height: avatarSize + Nheko.paddingMedium * (collapsed ? 2 : 2.75)
            width: ListView.view.width - ((scrollbar.interactive && scrollbar.visible && scrollbar.parent) ? scrollbar.width : 0)
            Accessible.name: roomName
            Accessible.selectable: true
            Accessible.selected: roomItem.selected
            hoverEnabled: true
            topInset: 2
            bottomInset: 2
            leftInset: collapsed ? 2 : Nheko.paddingMedium
            rightInset: leftInset

            background: Rectangle {
                color: roomItem.selected ? Nheko.theme.selection : (roomItem.hovered || roomItem.down ? roomPalette.alternateBase : "transparent")
                radius: 10
                border.width: roomItem.visualFocus ? 2 : 0
                border.color: roomItem.selected ? Nheko.theme.onSelection : Nheko.theme.focusRing
            }
            onClicked: {
                console.log("tapped " + roomId);
                if (!Rooms.currentRoom || Rooms.currentRoom.roomId !== roomId)
                    Rooms.setCurrentRoom(roomId);
                else
                    Rooms.resetCurrentRoom();
            }
            onPressAndHold: {
                if (!isInvite)
                    roomContextMenu.show(roomItem, roomId, tags);
            }

            // NOTE(Nico): We want to prevent the touch areas from overlapping. For some reason we need to add 1px of padding for that...
            Item {
                anchors.fill: parent
                anchors.margins: 1

                TapHandler {
                    id: roomItemTh

                    acceptedButtons: Qt.RightButton
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.Stylus | PointerDevice.TouchPad
                    gesturePolicy: TapHandler.ReleaseWithinBounds

                    onSingleTapped: {
                        if (!roomItem.isInvite)
                            roomContextMenu.show(roomItemTh.parent, roomId, tags);
                    }
                }
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: collapsed ? Nheko.paddingMedium : roomPage.sideInset
                anchors.rightMargin: anchors.leftMargin
                spacing: Nheko.paddingMedium * 1.25

                Avatar {
                    id: avatar

                    color: roomPalette.alternateBase
                    textColor: roomPalette.text
                    Layout.alignment: Qt.AlignVCenter
                    displayName: roomName
                    enabled: false
                    roomid: roomId
                    url: avatarUrl.replace("mxc://", "image://MxcImage/")
                    userid: isDirect ? directChatOtherUserId : ""
                    Layout.preferredWidth: avatarSize
                    Layout.preferredHeight: avatarSize

                    NotificationBubble {
                        id: collapsedNotificationBubble

                        anchors.bottom: parent.bottom
                        anchors.margins: -Nheko.paddingSmall
                        anchors.right: parent.right
                        bubbleBackgroundColor: roomItem.bubbleBackground
                        bubbleTextColor: roomItem.bubbleText
                        hasLoudNotification: roomItem.hasLoudNotification
                        mayBeVisible: collapsed && (isSpace ? Settings.spaceNotifications : true)
                        notificationCount: roomItem.notificationCount
                    }
                }
                ColumnLayout {
                    id: textContent

                    Layout.alignment: Qt.AlignLeft
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 3
                    visible: !collapsed

                    Item {
                        id: titleRow

                        Layout.alignment: Qt.AlignTop
                        Layout.fillWidth: true
                        Layout.preferredHeight: titleText.implicitHeight

                        ElidedLabel {
                            id: titleText

                            anchors.left: parent.left
                            anchors.right: timestamp.visible ? timestamp.left : (spaceNotificationBubble.visible ? spaceNotificationBubble.left : parent.right)
                            anchors.rightMargin: timestamp.visible || spaceNotificationBubble.visible ? Nheko.paddingSmall : 0
                            clip: true
                            color: roomItem.importantText
                            elideWidth: Math.max(0, width)
                            font.weight: roomItem.hasUnreadMessages || roomItem.selected ? Font.DemiBold : Font.Medium
                            fullText: TimelineManager.htmlEscape(roomName)
                            textFormat: Text.RichText
                        }
                        Label {
                            id: timestamp

                            anchors.baseline: titleText.baseline
                            anchors.right: parent.right
                            color: roomItem.unimportantText
                            font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 0.55)
                            text: time
                            visible: !isInvite && !isSpace
                        }
                        NotificationBubble {
                            id: spaceNotificationBubble

                            anchors.right: parent.right
                            bubbleBackgroundColor: roomItem.bubbleBackground
                            bubbleTextColor: roomItem.bubbleText
                            hasLoudNotification: roomItem.hasLoudNotification
                            mayBeVisible: !collapsed && (isSpace ? Settings.spaceNotifications : false)
                            notificationCount: roomItem.notificationCount
                            parent: isSpace ? titleRow : subtextRow
                        }
                    }
                    Item {
                        id: subtextRow

                        Layout.alignment: Qt.AlignBottom
                        Layout.fillWidth: true
                        Layout.preferredHeight: subtitleText.implicitHeight
                        visible: !isSpace

                        ElidedLabel {
                            id: subtitleText

                            anchors.left: parent.left
                            color: roomItem.unimportantText
                            elideWidth: Math.max(0, subtextRow.width - (subtextNotificationBubble.visible ? subtextNotificationBubble.implicitWidth + Nheko.paddingSmall : 0))
                            font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 0.65)
                            fullText: TimelineManager.htmlEscape(lastMessage)
                            textFormat: Text.RichText
                        }
                        NotificationBubble {
                            id: subtextNotificationBubble

                            anchors.baseline: subtitleText.baseline
                            anchors.right: parent.right
                            bubbleBackgroundColor: roomItem.bubbleBackground
                            bubbleTextColor: roomItem.bubbleText
                            hasLoudNotification: roomItem.hasLoudNotification
                            mayBeVisible: !collapsed
                            notificationCount: roomItem.notificationCount
                        }
                    }
                }
            }
            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: collapsed ? 2 : Nheko.paddingSmall
                color: roomPalette.highlight
                height: width
                radius: width / 2
                visible: hasUnreadMessages
                width: 5
            }
        }

        Connections {
            function onCurrentRoomChanged() {
                if (Rooms.currentRoom)
                    roomlist.positionViewAtIndex(Rooms.roomidToIndex(Rooms.currentRoom.roomId), ListView.Contain);
            }

            target: Rooms
        }
        Component {
            id: roomWindowComponent

            ApplicationWindow {
                id: roomWindowW

                property var room: null
                property var roomPreview: null

                color: palette.window
                height: 650
                minimumHeight: 150
                minimumWidth: 150
                title: room.plainRoomName
                width: 420

                Component.onCompleted: {
                    MainWindow.addPerRoomWindow(room.roomId || roomPreview.roomid, roomWindowW);
                    Nheko.setTransientParent(roomWindowW, null);
                }
                Component.onDestruction: MainWindow.removePerRoomWindow(room.roomId || roomPreview.roomid, roomWindowW)
                onActiveChanged: {
                    room.lastReadIdOnWindowFocus();
                }

                //flags: Qt.Window | Qt.WindowCloseButtonHint | Qt.WindowTitleHint
                Shortcut {
                    sequences: [StandardKey.Cancel]

                    // We don't want this to steal the focus from other dialogs!
                    // Workaround for https://qt-project.atlassian.net/browse/QTBUG-141691
                    id: s
                    enabled: Nheko.focusWindow == Nheko.findWindow(s)

                    onActivated: roomWindowW.close()
                }
                TimelineView {
                    id: timeline

                    anchors.fill: parent
                    privacyScreen: privacyScreen
                    room: roomWindowW.room
                    roomPreview: roomWindowW.roomPreview.roomid ? roomWindowW.roomPreview : null
                }
                PrivacyScreen {
                    id: privacyScreen

                    anchors.fill: parent
                    screenTimeout: Settings.privacyScreenTimeout
                    timelineRoot: timeline
                    visible: Settings.privacyScreen
                    windowTarget: roomWindowW
                }
            }
        }
        Menu {
            id: roomContextMenu

            property string roomid
            property var tags

            function show(parent, roomid_, tags_) {
                roomid = roomid_;
                tags = tags_;
                popup(parent);
            }

            Component.onCompleted: {
                if (roomContextMenu.popupType != undefined) {
                    roomContextMenu.popupType = 2; // Popup.Native with fallback on older Qt (<6.8.0)
                }
            }

            InputDialog {
                id: newTag

                prompt: qsTr("Enter the tag you want to use:")
                title: qsTr("New tag")

                onAccepted: function (text) {
                    Rooms.toggleTag(roomContextMenu.roomid, "u." + text, true);
                }
            }
            MenuItem {
                text: qsTr("Open separately")

                onTriggered: {
                    var roomWindow = roomWindowComponent.createObject(null, {
                            "room": Rooms.getRoomById(roomContextMenu.roomid),
                            "roomPreview": Rooms.getRoomPreviewById(roomContextMenu.roomid)
                        });
                    roomWindow.showNormal();
                    destroyOnClose(roomWindow);
                }
            }
            MenuItem {
                text: qsTr("Mark as read")

                onTriggered: Rooms.getRoomById(roomContextMenu.roomid).markRoomAsRead()
            }
            MenuItem {
                text: qsTr("Room settings")

                onTriggered: TimelineManager.openRoomSettings(roomContextMenu.roomid)
            }
            MenuItem {
                text: qsTr("Leave room")

                onTriggered: TimelineManager.openLeaveRoomDialog(roomContextMenu.roomid)
            }
            MenuItem {
                text: qsTr("Copy room link")

                onTriggered: Rooms.copyLink(roomContextMenu.roomid)
            }
            Menu {
                id: tagsMenu

                title: qsTr("Tag room as:")

                Instantiator {
                    model: Communities.tagsWithDefault

                    delegate: MenuItem {
                        property string t: modelData

                        checkable: true
                        checked: roomContextMenu.tags !== undefined && roomContextMenu.tags.includes(t)
                        text: {
                            switch (t) {
                            case "m.favourite":
                                return qsTr("Favourite");
                            case "m.lowpriority":
                                return qsTr("Low priority");
                            case "m.server_notice":
                                return qsTr("Server notice");
                            default:
                                return t.substring(2);
                            }
                        }

                        onTriggered: Rooms.toggleTag(roomContextMenu.roomid, t, checked)
                    }

                    onObjectAdded: (index, object) => tagsMenu.insertItem(index, object)
                    onObjectRemoved: (index, object) => tagsMenu.removeItem(object)
                }
                MenuItem {
                    text: qsTr("Create new tag...")

                    onTriggered: newTag.show()
                }
            }
            SpaceMenu {
                id: rootSpaceMenu

                roomid: roomContextMenu.roomid
            }
        }
    }
}
