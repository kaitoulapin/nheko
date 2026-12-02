// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

import "./emoji"
import "./voip"
import "./ui"
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import im.nheko

Rectangle {
    id: inputBar

    readonly property int horizontalMargin: width < 520 ? Nheko.paddingMedium : Nheko.paddingLarge + Nheko.paddingSmall
    readonly property int lowerMargin: width < 520 ? Nheko.paddingMedium : Nheko.paddingLarge
    readonly property string text: messageInput.text
    readonly property bool actionsInMenu: row.width < fileButton.implicitWidth + emojiButton.implicitWidth
                                         + stickerButton.implicitWidth + (CallManager.callsSupported ? callButton.implicitWidth : 0)
                                         + sendButton.implicitWidth + 5 * row.columnSpacing

    Layout.fillWidth: true
    Layout.preferredHeight: (row.visible ? row.implicitHeight + 2 * Nheko.paddingMedium : permissionNote.implicitHeight) + Nheko.paddingMedium + lowerMargin
    color: palette.base

    component ComposerButton: AbstractButton {
        id: action

        required property string image

        implicitWidth: 30
        implicitHeight: 32
        focusPolicy: Qt.TabFocus
        hoverEnabled: true
        Accessible.name: text
        ToolTip.text: text
        ToolTip.visible: hovered
        ToolTip.delay: Nheko.tooltipDelay

        background: Rectangle {
            radius: 7
            color: action.down || action.hovered ? Nheko.theme.selection : "transparent"
            border.color: action.down || action.hovered ? Nheko.theme.onSelection : Nheko.theme.focusRing
            border.width: action.visualFocus ? 2 : 0
        }
        contentItem: Item {
            Image {
                anchors.centerIn: parent
                sourceSize.width: 19
                sourceSize.height: 19
                source: "image://colorimage/" + action.image + "?" + (action.down || action.hovered ? Nheko.theme.onSelection : Nheko.theme.mutedText)
            }
        }
        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }

    Component {
        id: placeCallDialog

        PlaceCall {
        }
    }
    Component {
        id: screenShareDialog

        ScreenShare {
        }
    }
    Action {
        id: fileAction

        text: qsTr("Send a file")
        onTriggered: room.input.openFileSelection()
    }
    Action {
        id: emojiAction

        text: qsTr("Emoji")
        onTriggered: {
            if (emojiPopup.visible)
                emojiPopup.close();
            else
                emojiPopup.show(inputBar.actionsInMenu ? moreButton : emojiButton, room.roomId, function (plaintext, markdown) {
                    messageInput.insert(messageInput.cursorPosition, markdown);
                    TimelineManager.focusMessageInput();
                });
        }
    }
    Action {
        id: stickerAction

        text: qsTr("Stickers")
        onTriggered: {
            if (stickerPopup.visible)
                stickerPopup.close();
            else
                stickerPopup.show(inputBar.actionsInMenu ? moreButton : stickerButton, room.roomId, function (row) {
                    room.input.sticker(row);
                    TimelineManager.focusMessageInput();
                });
        }
    }
    StickerPicker {
        id: emojiPopup

        emoji: true
    }
    StickerPicker {
        id: stickerPopup

        emoji: false
    }
    Action {
        id: callAction

        text: CallManager.isOnCall ? qsTr("Hang up") : (CallManager.isOnCallOnOtherDevice ? qsTr("Already on a call") : qsTr("Place a call"))
        enabled: !!room && !CallManager.haveCallInvite && (CallManager.isOnCall || !CallManager.isOnCallOnOtherDevice)
        onTriggered: {
            if (CallManager.isOnCall) {
                CallManager.hangUp();
            } else {
                const dialog = placeCallDialog.createObject(timelineRoot);
                dialog.open();
                timelineRoot.destroyOnClose(dialog);
            }
        }
    }
    Rectangle {
        id: frame

        anchors.fill: parent
        anchors.leftMargin: inputBar.horizontalMargin
        anchors.rightMargin: inputBar.horizontalMargin
        anchors.topMargin: Nheko.paddingMedium
        anchors.bottomMargin: inputBar.lowerMargin
        color: palette.base
        border.color: messageInput.activeFocus ? Nheko.theme.focusRing : Nheko.theme.separator
        radius: 14
        visible: row.visible
    }
    GridLayout {
        id: row

        anchors.fill: frame
        anchors.margins: Nheko.paddingMedium
        columnSpacing: 2
        rowSpacing: Nheko.paddingSmall
        visible: room ? room.permissions.canSend(room.isEncrypted ? MtxEvent.Encrypted :  MtxEvent.TextMessage) : false

        ScrollView {
            id: textInput

            Layout.row: 0
            Layout.column: 0
            Layout.columnSpan: 6
            Layout.minimumWidth: 0
            Layout.fillWidth: true
            Layout.maximumHeight: Window.height / 4
            Layout.minimumHeight: fontMetrics.lineSpacing
            Layout.preferredHeight: contentHeight
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            contentWidth: availableWidth

            TextArea {
                id: messageInput

                property int completerTriggeredAt: 0
                property string lastChar

                function insertCompletion(completion) {
                    messageInput.remove(completerTriggeredAt, cursorPosition);
                    messageInput.insert(cursorPosition, completion);
                    let userid = completer.currentUserid();
                    if (userid) {
                        room.input.addMention(userid, completion);
                    }
                }
                function openCompleter(pos, type) {
                    if (popup.opened)
                        return;
                    completerTriggeredAt = pos;
                    completer.completerName = type;
                    popup.open();
                    completer.completer.setSearchString(messageInput.getText(completerTriggeredAt, cursorPosition) + messageInput.preeditText);
                }
                function positionCursorAtEnd() {
                    cursorPosition = messageInput.length;
                }
                function positionCursorAtStart() {
                    cursorPosition = 0;
                }

                background: null
                bottomPadding: 2
                color: palette.text
                focus: true
                leftPadding: Nheko.paddingMedium
                padding: 0
                placeholderText: qsTr("Write a message...")
                placeholderTextColor: Nheko.theme.mutedText
                selectByMouse: true
                topPadding: Nheko.paddingSmall
                verticalAlignment: TextEdit.AlignVCenter
                width: textInput.width
                wrapMode: TextEdit.Wrap

                Keys.onPressed: event => {
                    if (event.matches(StandardKey.Paste)) {
                        event.accepted = room.input.tryPasteAttachment(false);
                    } else if (event.key == Qt.Key_Space) {
                        // close popup if user enters space after colon
                        if (cursorPosition == completerTriggeredAt + 1)
                            popup.close();
                        if (popup.opened && completer.count <= 0)
                            popup.close();
                    } else if (event.modifiers == Qt.ControlModifier && event.key == Qt.Key_U) {
                        messageInput.clear();
                    } else if (event.modifiers == Qt.ControlModifier && event.key == Qt.Key_P) {
                        messageInput.text = room.input.previousText();
                    } else if (event.modifiers == Qt.ControlModifier && event.key == Qt.Key_N) {
                        messageInput.text = room.input.nextText();
                    } else if (event.key == Qt.Key_Escape && popup.opened) {
                        completer.completerName = "";
                        popup.close();
                        event.accepted = true;
                    } else if (event.matches(StandardKey.SelectAll) && popup.opened) {
                        completer.completerName = "";
                        popup.close();
                    } else if (event.key == Qt.Key_Enter || event.key == Qt.Key_Return) {
                        // Handling popup takes priority over newline and sending message.
                        if (popup.opened &&
                            (event.modifiers == Qt.NoModifier
                            || event.modifiers == Qt.ShiftModifier
                            || event.modifiers == Qt.ControlModifier)
                        ) {
                            var currentCompletion = completer.currentCompletion();
                            let userid = completer.currentUserid();

                            completer.completerName = "";
                            popup.close();

                            if (currentCompletion) {
                                messageInput.insertCompletion(currentCompletion);
                                if (userid) {
                                    console.log(userid);
                                    room.input.addMention(userid, currentCompletion);
                                }
                            }
                            event.accepted = true;
                        }
                        // Send message Enter key combination event.
                        else if (Settings.sendMessageKey == 0 && event.modifiers == Qt.NoModifier
                              || Settings.sendMessageKey == 1 && event.modifiers == Qt.ShiftModifier
                              || Settings.sendMessageKey == 2 && event.modifiers == Qt.ControlModifier
                        ) {
                            room.input.send();
                            event.accepted = true;
                        }
                        // Add newline Enter key combination event.
                        else if (Settings.sendMessageKey == 0 && event.modifiers == Qt.ShiftModifier
                              || Settings.sendMessageKey == 1 && event.modifiers == Qt.NoModifier
                              || Settings.sendMessageKey == 2 && event.modifiers == Qt.ShiftModifier
                        ) {
                            messageInput.insert(messageInput.cursorPosition, "\n");
                            event.accepted = true;
                        }
                        // Any other Enter key combo is ignored here.
                    } else if (event.key == Qt.Key_Tab && (event.modifiers == Qt.NoModifier || event.modifiers == Qt.ShiftModifier)) {
                        event.accepted = true;
                        if (popup.opened) {
                            if (event.modifiers & Qt.ShiftModifier)
                                completer.down();
                            else
                                completer.up();
                        } else {
                            var pos = cursorPosition - 1;
                            while (pos > -1) {
                                var t = messageInput.getText(pos, pos + 1);
                                console.log('"' + t + '"');
                                if (t == '@') {
                                    messageInput.openCompleter(pos, "user");
                                    return;
                                } else if (t == ' ' || t == '\t') {
                                    messageInput.openCompleter(pos + 1, "user");
                                    return;
                                } else if (t == ':') {
                                    messageInput.openCompleter(pos, "emoji");
                                    return;
                                } else if (t == '~') {
                                    messageInput.openCompleter(pos, "customEmoji");
                                    return;
                                }
                                pos = pos - 1;
                            }
                            // At start of input
                            messageInput.openCompleter(0, "user");
                        }
                    } else if (event.key == Qt.Key_Up && popup.opened) {
                        event.accepted = true;
                        completer.up();
                    } else if ((event.key == Qt.Key_Down || event.key == Qt.Key_Backtab) && popup.opened) {
                        event.accepted = true;
                        completer.down();
                    } else if (event.key == Qt.Key_Up && (event.modifiers == Qt.NoModifier || event.modifiers == Qt.KeypadModifier)) {
                        if (cursorPosition == 0) {
                            event.accepted = true;
                            var idx = room.edit ? room.idToIndex(room.edit) + 1 : 0;
                            while (true) {
                                var id = room.indexToId(idx);
                                if (!id || room.getDump(id, "").isEditable) {
                                    room.edit = id;
                                    cursorPosition = 0;
                                    Qt.callLater(positionCursorAtEnd);
                                    break;
                                }
                                idx++;
                            }
                        } else if (positionAt(0, cursorRectangle.y + cursorRectangle.height / 2) === 0) {
                            event.accepted = true;
                            positionCursorAtStart();
                        }
                    } else if (event.key == Qt.Key_Down && (event.modifiers == Qt.NoModifier || event.modifiers == Qt.KeypadModifier)) {
                        if (cursorPosition == messageInput.length && room.edit) {
                            event.accepted = true;
                            var idx = room.idToIndex(room.edit) - 1;
                            while (true) {
                                var id = room.indexToId(idx);
                                if (!id || room.getDump(id, "").isEditable) {
                                    room.edit = id;
                                    Qt.callLater(positionCursorAtStart);
                                    break;
                                }
                                idx--;
                            }
                        } else if (positionAt(width, cursorRectangle.y + cursorRectangle.height / 2) === messageInput.length) {
                            event.accepted = true;
                            positionCursorAtEnd();
                        }
                    }
                }
                // Ensure that we get escape key press events first.
                Keys.onShortcutOverride: event => event.accepted = (popup.opened && (event.key === Qt.Key_Escape || event.key === Qt.Key_Tab || event.key === Qt.Key_Enter || event.key === Qt.Key_Space))
                onCursorPositionChanged: {
                    if (!room)
                        return;
                    room.input.updateState(selectionStart, selectionEnd, cursorPosition, text);
                    if (popup.opened && cursorPosition <= completerTriggeredAt)
                        popup.close();
                    if (popup.opened)
                        completer.completer.setSearchString(messageInput.getText(completerTriggeredAt, cursorPosition) + messageInput.preeditText);
                }
                onPreeditTextChanged: {
                    if (popup.opened)
                        completer.completer.setSearchString(messageInput.getText(completerTriggeredAt, cursorPosition) + messageInput.preeditText);
                }
                onSelectionEndChanged: room.input.updateState(selectionStart, selectionEnd, cursorPosition, text)
                onSelectionStartChanged: room.input.updateState(selectionStart, selectionEnd, cursorPosition, text)
                onTextChanged: {
                    if (room)
                        room.input.updateState(selectionStart, selectionEnd, cursorPosition, text);
                    forceActiveFocus();
                    if (cursorPosition > 0)
                        lastChar = text.charAt(cursorPosition - 1);
                    else
                        lastChar = '';
                    if (lastChar == '@') {
                        messageInput.openCompleter(selectionStart - 1, "user");
                    } else if (lastChar == ':') {
                        messageInput.openCompleter(selectionStart - 1, "emoji");
                    } else if (lastChar == '#') {
                        messageInput.openCompleter(selectionStart - 1, "roomAliases");
                    } else if (lastChar == "/" && cursorPosition == 1) {
                        messageInput.openCompleter(selectionStart - 1, "command");
                    }
                }

                Connections {
                    function onRoomChanged() {
                        messageInput.clear();
                        if (room)
                            messageInput.append(room.input.text);
                        completer.completerName = "";
                        messageInput.forceActiveFocus();
                    }

                    target: timelineView
                }
                Connections {
                    function onCompletionClicked(completion) {
                        messageInput.insertCompletion(completion);
                    }

                    target: completer
                }
                Popup {
                    id: popup

                    background: null
                    padding: 0
                    x: messageInput.positionToRectangle(messageInput.completerTriggeredAt).x
                    y: messageInput.positionToRectangle(messageInput.completerTriggeredAt).y - height

                    enter: Transition {
                        NumberAnimation {
                            duration: 100
                            from: 0
                            property: "opacity"
                            to: 1
                        }
                    }
                    exit: Transition {
                        NumberAnimation {
                            duration: 100
                            from: 1
                            property: "opacity"
                            to: 0
                        }
                    }

                    contentItem: Completer {
                        id: completer

                        rowMargin: 2
                        rowSpacing: 0
                    }
                }
                Connections {
                    function onTextChanged(newText) {
                        messageInput.text = newText;
                        messageInput.cursorPosition = newText.length;
                    }

                    ignoreUnknownSignals: true
                    target: room ? room.input : null
                }
                Connections {
                    function onEditChanged() {
                        messageInput.forceActiveFocus();
                    }
                    function onReplyChanged() {
                        messageInput.forceActiveFocus();
                    }
                    function onThreadChanged() {
                        messageInput.forceActiveFocus();
                    }

                    ignoreUnknownSignals: true
                    target: room
                }
                Connections {
                    function onFocusInput() {
                        messageInput.forceActiveFocus();
                    }

                    target: TimelineManager
                }
                MouseArea {
                    acceptedButtons: Qt.MiddleButton
                    // workaround for wrong cursor shape on some platforms
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor

                    onPressed: mouse => mouse.accepted = room.input.tryPasteAttachment(true)
                }
            }
        }
        ComposerButton {
            id: fileButton

            Layout.column: 0
            Layout.row: 1
            action: fileAction
            image: ":/icons/icons/ui/attach.svg"
            visible: !inputBar.actionsInMenu
        }
        ComposerButton {
            id: emojiButton

            Layout.column: 1
            Layout.row: 1
            action: emojiAction
            image: ":/icons/icons/ui/smile.svg"
            visible: !inputBar.actionsInMenu
        }
        ComposerButton {
            id: stickerButton

            Layout.column: 2
            Layout.row: 1
            action: stickerAction
            image: ":/icons/icons/ui/sticky-note-solid.svg"
            visible: !inputBar.actionsInMenu
        }
        ComposerButton {
            id: callButton

            Layout.column: 3
            Layout.row: 1
            action: callAction
            image: CallManager.isOnCall ? ":/icons/icons/ui/end-call.svg" : ":/icons/icons/ui/place-call.svg"
            opacity: enabled ? 1 : 0.3
            visible: !inputBar.actionsInMenu && CallManager.callsSupported
        }
        ComposerButton {
            id: moreButton

            Layout.column: 0
            Layout.row: 1
            text: qsTr("More actions")
            image: ":/icons/icons/ui/options.svg"
            visible: inputBar.actionsInMenu

            onClicked: moreMenu.popup(moreButton)

            Menu {
                id: moreMenu

                MenuItem { action: fileAction }
                MenuItem { action: emojiAction }
                MenuItem { action: stickerAction }
                MenuItem {
                    action: callAction
                    visible: CallManager.callsSupported
                    enabled: visible && callAction.enabled
                    height: visible ? implicitHeight : 0
                }
            }
        }
        Item {
            Layout.row: 1
            Layout.column: 4
            Layout.fillWidth: true
        }
        AbstractButton {
            id: sendButton

            Layout.row: 1
            Layout.column: 5
            implicitHeight: Math.max(32, sendContent.implicitHeight + Nheko.paddingMedium)
            implicitWidth: sendContent.implicitWidth + (inputBar.width < 340 ? 16 : 24)
            focusPolicy: Qt.TabFocus
            hoverEnabled: true
            text: qsTr("Send")
            Accessible.name: text
            ToolTip.text: text
            ToolTip.visible: hovered
            ToolTip.delay: Nheko.tooltipDelay

            background: Rectangle {
                radius: 8
                color: sendButton.down ? Qt.darker(inputBar.palette.highlight, 1.06) : sendButton.hovered ? Qt.lighter(inputBar.palette.highlight, 1.08) : inputBar.palette.highlight
                border.color: inputBar.palette.highlightedText
                border.width: sendButton.visualFocus ? 2 : 0
            }
            contentItem: Item {
                RowLayout {
                    id: sendContent

                    anchors.centerIn: parent
                    spacing: 7

                    Label {
                        text: sendButton.text
                        color: inputBar.palette.highlightedText
                        font.weight: Font.DemiBold
                        visible: inputBar.width >= 340
                    }
                    Image {
                        source: "image://colorimage/:/icons/icons/ui/send.svg?" + inputBar.palette.highlightedText
                        sourceSize.width: 16
                        sourceSize.height: 16
                    }
                }
            }
            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            onClicked: room.input.send()
        }
    }
    Rectangle {
        id: uploadIndicator

        parent: inputBar.actionsInMenu ? moreButton : fileButton
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        // Keep the overflow icon exposed while its menu also hosts the other actions.
        width: inputBar.actionsInMenu ? parent.width / 2 : parent.width
        height: inputBar.actionsInMenu ? parent.height / 2 : parent.height
        color: inputBar.color
        radius: 6
        visible: !!room && room.input.uploading

        Spinner {
            anchors.centerIn: parent
            height: Math.min(parent.height / 2, parent.width * 0.4)
            running: uploadIndicator.visible
        }
    }
    Label {
        id: permissionNote

        anchors.centerIn: parent
        width: parent.width - 2 * inputBar.horizontalMargin
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: Nheko.theme.mutedText
        text: qsTr("You don't have permission to send messages in this room")
        visible: !!room && !row.visible
    }
}
