// SPDX-FileCopyrightText: Nheko Contributors
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import im.nheko

// This class is for showing Reactions in the timeline row, not for
// adding new reactions via the emoji picker
Flow {
    id: reactionFlow

    property string eventId

    property alias reactions: repeater.model

    spacing: Nheko.paddingSmall
    topPadding: repeater.count ? Nheko.paddingSmall : 0

    Repeater {
        id: repeater

        delegate: AbstractButton {
            id: reaction

            readonly property bool selected: modelData.selfReactedEvent !== ''
            readonly property color foreground: hovered ? palette.highlightedText : (selected ? Nheko.theme.onSelection : palette.text)

            ToolTip.delay: Nheko.tooltipDelay
            ToolTip.visible: hovered
            hoverEnabled: true
            horizontalPadding: Nheko.paddingMedium
            verticalPadding: 2

            background: Rectangle {
                border.color: reaction.visualFocus || reaction.selected ? palette.highlight : Nheko.theme.separator
                border.width: 1
                color: reaction.hovered ? palette.highlight : (reaction.selected ? Nheko.theme.selection : palette.window)
                radius: reaction.height / 2
            }
            contentItem: Row {
                spacing: Nheko.paddingSmall

                TextMetrics {
                    id: textMetrics

                    elide: Text.ElideRight
                    elideWidth: 150
                    font.family: Settings.emojiFont != "" ? Settings.emojiFont : undefined
                    text: modelData.displayKey
                }
                Text {
                    id: reactionText

                    anchors.baseline: reactionCounter.baseline
                    color: reaction.foreground
                    font.family: Settings.emojiFont != "" ? Settings.emojiFont : undefined
                    textFormat: TextEdit.RichText
                    maximumLineCount: 1
                    text: {
                        // When an emoji font is selected that doesn't have …, it is dropped from elidedText. So we add it back.
                        if (textMetrics.elidedText !== modelData.displayKey) {
                            if (!textMetrics.elidedText.endsWith("…")) {
                                return textMetrics.elidedText + "…";
                            }
                        }
                        return textMetrics.elidedText;
                    }
                    visible: !modelData.key.startsWith("mxc://")
                }
                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    fillMode: Image.PreserveAspectFit
                    height: textMetrics.height
                    mipmap: true
                    source: modelData.key.startsWith("mxc://") ? (modelData.key.replace("mxc://", "image://MxcImage/") + "?scale") : ""
                    visible: modelData.key.startsWith("mxc://")
                    width: textMetrics.height
                }
                Text {
                    id: reactionCounter

                    anchors.verticalCenter: parent.verticalCenter
                    color: reaction.foreground
                    font.pointSize: fontMetrics.font.pointSize * 0.9
                    font.weight: Font.DemiBold
                    text: modelData.count
                }
            }

            Component.onCompleted: {
                ToolTip.text = Qt.binding(function () {
                        if (textMetrics.elidedText === textMetrics.text) {
                            return modelData.users;
                        }
                        return modelData.displayKey + "\n" + modelData.users;
                    });
            }
            onClicked: {
                console.debug("Picked " + modelData.key + "in response to " + reactionFlow.eventId + ". selfReactedEvent: " + modelData.selfReactedEvent);
                room.input.reaction(reactionFlow.eventId, modelData.key);
            }
        }
    }
}
