/*
 * SPDX-FileCopyrightText: 2022 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.flownexplayer

Popup {
    id: root

    signal submitted(string text)
    property string lastText: ""
    property string placeholderText: ""
    property string buttonText: ""
    property alias warningText: warningMessage.text

    modal: true

    topPadding: 8
    bottomPadding: 8
    leftPadding: 16
    rightPadding: 16

    background: Rectangle {
        color: ThemeResolver.gray900
        radius: 0
        border.width: 1
        border.color: ThemeResolver.black

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: "transparent"
            border.width: 1
            border.color: ThemeResolver.menuBorderInner
        }
    }

    enter: Transition {
        NumberAnimation {
            properties: "scale, opacity"
            from: 0.95
            to: 1.0
            duration: 100
            easing.type: Easing.OutQuad
        }
    }

    exit: Transition {
        NumberAnimation {
            properties: "scale, opacity"
            from: 1.0
            to: 0.95
            duration: 80
            easing.type: Easing.InQuad
        }
    }

    Overlay.modal: Rectangle {
        color: "#80000000"
    }

    onOpened: {
        textField.forceActiveFocus(Qt.MouseFocusReason)
        textField.selectAll()
    }

    contentItem: RowLayout {
        anchors.fill: parent

        Label {
            id: warningMessage

            visible: text !== ""
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            onLinkActivated: (link) => Qt.openUrlExternally(link)

            Layout.fillWidth: true
        }

        TextField {
            id: textField

            text: root.lastText
            placeholderText: root.placeholderText
            visible: root.warningText === ""

            Layout.fillWidth: true
            implicitHeight: 40
            leftPadding: 10
            rightPadding: 10
            color: ThemeResolver.white
            placeholderTextColor: ThemeResolver.black600
            selectionColor: ThemeResolver.accent
            selectedTextColor: ThemeResolver.black
            background: Rectangle {
                color: "#121212"
                radius: ThemeResolver.smallRadius
                border.width: 1
                border.color: textField.activeFocus ? ThemeResolver.accent : "#2A2A2A"
            }

            Keys.onPressed: function(event) {
                switch(event.key) {
                case Qt.Key_Enter:
                case Qt.Key_Return:
                    submitButton.clicked()
                    return;
                case Qt.Key_Escape:
                    root.close()
                    return;
                }
            }
        }

        Button {
            id: submitButton

            visible: root.warningText === ""
            text: root.buttonText
            implicitHeight: 40
            leftPadding: 16
            rightPadding: 16
            contentItem: Text {
                text: submitButton.text
                color: ThemeResolver.black
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: submitButton.down ? ThemeResolver.accentPressed
                       : (submitButton.hovered ? ThemeResolver.accentHover : ThemeResolver.accent)
                radius: ThemeResolver.smallRadius
            }

            onClicked: {
                root.submitted(textField.text)
                root.close()
                textField.clear()
            }
        }
    }
}
