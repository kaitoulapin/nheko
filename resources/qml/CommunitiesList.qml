// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

import "./components"
import QtQml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import im.nheko

Page {
    id: communitySidebar

    property int avatarSize: Math.ceil(fontMetrics.lineSpacing * 1.5)
    property bool collapsed: false

    background: Rectangle {
        color: Nheko.theme.navigation
    }

    header: Item {
        implicitHeight: Math.max(66, communitySidebar.avatarSize * 2.5)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Nheko.paddingMedium * 1.5
            anchors.rightMargin: anchors.leftMargin
            spacing: Nheko.paddingMedium

            Image {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                Layout.preferredWidth: Math.min(parent.width, communitySidebar.avatarSize * 1.35)
                Layout.preferredHeight: Layout.preferredWidth
                sourceSize.width: width * Screen.devicePixelRatio
                sourceSize.height: height * Screen.devicePixelRatio
                fillMode: Image.PreserveAspectFit
                source: "qrc:/logos/nheko-128.png"
                Accessible.name: "Nheko"
            }
            Label {
                Layout.fillWidth: true
                color: Nheko.theme.onNavigation
                font.weight: Font.DemiBold
                text: "Nheko"
                visible: !communitySidebar.collapsed
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.leftMargin: Nheko.paddingMedium * 1.5
            anchors.right: parent.right
            anchors.rightMargin: anchors.leftMargin
            height: 1
            color: Nheko.theme.onNavigation
            opacity: 0.2
        }
    }

    // HACK: https://bugreports.qt.io/browse/QTBUG-83972, qtwayland cannot auto hide menu
    Connections {
        function onHideMenu() {
            communityContextMenu.close();
        }

        target: MainWindow
    }
    ListView {
        id: communitiesList

        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height
        clip: true
        topMargin: Nheko.paddingMedium
        bottomMargin: Nheko.paddingMedium
        activeFocusOnTab: true
        keyNavigationEnabled: true
        model: Communities.filtered()
        boundsBehavior: Flickable.StopAtBounds

        Keys.onPressed: event => {
            if (!currentItem)
                return;
            const plainKey = event.modifiers === Qt.NoModifier || event.modifiers === Qt.KeypadModifier;
            if ((event.key === Qt.Key_Menu && event.modifiers === Qt.NoModifier)
                    || (event.key === Qt.Key_F10 && event.modifiers === Qt.ShiftModifier)) {
                currentItem.openActions(true);
            } else if (plainKey && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)) {
                currentItem.activate();
            } else if (plainKey && currentItem.model.collapsible && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                const collapseKey = effectiveLayoutDirection === Qt.RightToLeft ? Qt.Key_Right : Qt.Key_Left;
                currentItem.model.collapsed = event.key === collapseKey;
            } else {
                return;
            }
            event.accepted = true;
        }

        ScrollBar.vertical: ScrollBar {
            id: scrollbar

            parent: !collapsed && Settings.scrollbarsInRoomlist ? communitiesList : null
        }
        delegate: ItemDelegate {
            id: communityItem

            required property int index
            required property var model
            readonly property bool selected: Communities.currentTagId === model.id
            readonly property bool activeSurface: selected || hovered || down
            readonly property color foreground: activeSurface ? Nheko.theme.onNavigationActive : Nheko.theme.onNavigation

            function activate() {
                communitiesList.currentIndex = index;
                Communities.setCurrentTagId(model.id);
            }
            function openActions(atItem) {
                communityContextMenu.show(communityItem, model.id, model.hidden, model.muted, atItem);
            }

            ToolTip.delay: Nheko.tooltipDelay
            ToolTip.text: model.tooltip
            ToolTip.visible: hovered && collapsed
            Accessible.name: model.displayName
            Accessible.selectable: true
            Accessible.selected: communityItem.selected
            activeFocusOnTab: false
            hoverEnabled: true
            height: communitySidebar.avatarSize + Nheko.paddingMedium * 2.5
            width: ListView.view.width - ((scrollbar.interactive && scrollbar.visible && scrollbar.parent) ? scrollbar.width : 0)
            topInset: 2
            bottomInset: 2
            leftInset: Nheko.paddingMedium
            rightInset: leftInset

            background: Rectangle {
                color: communityItem.activeSurface ? Nheko.theme.navigationActive : "transparent"
                radius: 10
                border.width: communitiesList.activeFocus && communityItem.ListView.isCurrentItem ? 2 : 0
                border.color: communityItem.foreground
            }
            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                height: communitySidebar.avatarSize * 0.7
                width: 3
                radius: width / 2
                color: Nheko.theme.onNavigation
                visible: communityItem.selected
            }

            onClicked: activate()
            onPressAndHold: openActions(false)

            Item {
                anchors.fill: parent

                TapHandler {
                    acceptedButtons: Qt.RightButton
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.Stylus | PointerDevice.TouchPad
                    gesturePolicy: TapHandler.ReleaseWithinBounds

                    onSingleTapped: communityItem.openActions(false)
                }
            }
            RowLayout {
                id: r

                anchors.fill: parent
                anchors.leftMargin: communitySidebar.collapsed ? 0 : Nheko.paddingMedium * 1.5 + fontMetrics.lineSpacing * model.depth
                anchors.rightMargin: communitySidebar.collapsed ? 0 : Nheko.paddingMedium * 1.5
                spacing: Nheko.paddingMedium

                ImageButton {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: fontMetrics.lineSpacing
                    Layout.preferredWidth: fontMetrics.lineSpacing
                    ToolTip.delay: Nheko.tooltipDelay
                    ToolTip.text: model.collapsed ? qsTr("Expand") : qsTr("Collapse")
                    ToolTip.visible: hovered
                    hoverEnabled: true
                    buttonTextColor: communityItem.foreground
                    highlightColor: communityItem.foreground
                    image: model.collapsed ? ":/icons/icons/ui/collapsed.svg" : ":/icons/icons/ui/expanded.svg"
                    visible: !communitySidebar.collapsed && model.collapsible

                    onClicked: model.collapsed = !model.collapsed
                }
                Item {
                    Layout.preferredWidth: fontMetrics.lineSpacing
                    visible: !communitySidebar.collapsed && !model.collapsible && Communities.containsSubspaces
                }
                Avatar {
                    id: avatar

                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    color: "transparent"
                    opacity: model.hidden && !communityItem.activeSurface ? 0.65 : 1
                    displayName: model.displayName
                    enabled: false
                    Layout.preferredHeight: avatarSize
                    roomid: model.id
                    textColor: communityItem.foreground
                    url: {
                        if (model.avatarUrl?.startsWith("mxc://") == true)
                            return model.avatarUrl.replace("mxc://", "image://MxcImage/");
                        else if ((model.avatarUrl?.length ?? 0) > 0)
                            return model.avatarUrl;
                        else
                            return "";
                    }
                    Layout.preferredWidth: avatarSize

                    NotificationBubble {
                        anchors.bottom: avatar.bottom
                        anchors.margins: -Nheko.paddingSmall
                        anchors.right: avatar.right
                        bubbleBackgroundColor: Nheko.theme.onNavigation
                        bubbleTextColor: Nheko.theme.navigation
                        font.pixelSize: Math.ceil(fontMetrics.lineSpacing * 0.48)
                        hasLoudNotification: model.hasLoudNotification
                        mayBeVisible: communitySidebar.collapsed && !model.muted && Settings.spaceNotifications
                        notificationCount: model.unreadMessages
                    }
                }
                ElidedLabel {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.fillWidth: true
                    color: communityItem.foreground
                    font.weight: communityItem.selected ? Font.DemiBold : Font.Normal
                    opacity: model.hidden && !communityItem.activeSurface ? 0.65 : 1
                    elideWidth: width
                    fullText: model.displayName
                    textFormat: Text.PlainText
                    visible: !communitySidebar.collapsed
                }
                NotificationBubble {
                    Layout.alignment: Qt.AlignRight
                    Layout.leftMargin: Nheko.paddingSmall
                    bubbleBackgroundColor: Nheko.theme.onNavigation
                    bubbleTextColor: Nheko.theme.navigation
                    hasLoudNotification: model.hasLoudNotification
                    mayBeVisible: !communitySidebar.collapsed && !model.muted && Settings.spaceNotifications
                    notificationCount: model.unreadMessages
                }
            }
        }

        Menu {
            id: communityContextMenu

            property bool hidden
            property bool muted
            property string tagId

            function show(parent, id_, hidden_, muted_, atItem) {
                tagId = id_;
                hidden = hidden_;
                muted = muted_;
                if (atItem)
                    popup(parent, (communitiesList.effectiveLayoutDirection === Qt.RightToLeft) ? parent.leftInset : parent.width - parent.rightInset, parent.height / 2);
                else
                    popup(parent);
            }

            Component.onCompleted: {
                if (communityContextMenu.popupType != undefined) {
                    communityContextMenu.popupType = 2; // Popup.Native with fallback on older Qt (<6.8.0)
                }
            }


            MenuItem {
                checkable: true
                checked: communityContextMenu.muted
                text: qsTr("Do not show notification counts for this community or tag.")

                onTriggered: Communities.toggleTagMute(communityContextMenu.tagId)
            }
            MenuItem {
                checkable: true
                checked: communityContextMenu.hidden
                text: qsTr("Hide rooms with this tag or from this community by default.")

                onTriggered: Communities.toggleTagId(communityContextMenu.tagId)
            }
        }
    }
}
