/*
    SPDX-FileCopyrightText: 2025 Jean-Baptiste Mardelle <jb@kdenlive.org>
    SPDX-FileCopyrightText: 2026 FavorOS

    SPDX-License-Identifier: GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

// What is seen while Favor Cut starts. Everything that moves here is moved by the drawing thread: the program itself is
// busy with loading.

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Window

import org.kde.ki18n

Window {
    id: splash
    property string version
    property bool crashRecovery: false
    property bool wasUpgraded: false
    readonly property bool asks: crashRecovery || wasUpgraded
    property bool answered: false
    property string working: ""

    signal timeout
    signal openLink(string url)
    signal openBlank()
    signal resetConfig()

    visible: true
    color: "transparent"
    title: KI18n.i18n("Favor Cut")
    modality: Qt.WindowModal
    flags: (asks ? 0 : Qt.SplashScreen) | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    width: 640
    height: 360

    function fade() { away.start() }
    function hideWindow() { splash.visible = false }
    function displayProgress(message) { working = message }
    function go() {
        answered = true
        working = KI18n.i18n("Starting…")
        splash.openBlank()
    }

    Component.onCompleted: {
        splash.x = Math.round((Screen.width - splash.width) / 2)
        splash.y = Math.round((Screen.height - splash.height) / 2)
        content.forceActiveFocus()
    }

    component Push: AbstractButton {
        id: push
        property bool strong: false
        implicitHeight: 38
        implicitWidth: label.implicitWidth + 32
        hoverEnabled: true
        scale: down ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: UiUtils.theme.fast; easing.type: Easing.OutCubic } }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
        background: Rectangle {
            radius: 10
            color: push.strong ? (push.hovered ? Qt.lighter(UiUtils.theme.accent, 1.12) : UiUtils.theme.accent)
                               : push.hovered ? UiUtils.theme.hover : UiUtils.theme.raised
            border.width: push.visualFocus ? 2 : 1
            border.color: push.visualFocus ? UiUtils.theme.text : push.strong ? "transparent" : UiUtils.theme.border
            Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } }
        }
        contentItem: Text {
            id: label
            text: push.text
            color: push.strong ? UiUtils.theme.onAccent : UiUtils.theme.text
            font.pixelSize: 13
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    Rectangle {
        id: content
        anchors.fill: parent
        radius: 18
        color: UiUtils.theme.window
        border.width: 1
        border.color: UiUtils.theme.borderStrong
        focus: true
        Keys.onEscapePressed: if (splash.asks && !splash.answered) splash.go()
        Keys.onReturnPressed: if (splash.asks && !splash.answered) splash.go()

        OpacityAnimator { id: away; target: content; from: 1; to: 0; duration: UiUtils.theme.moves ? 420 : 0; easing.type: Easing.InCubic }
        OpacityAnimator { target: content; from: 0; to: 1; duration: 260; running: UiUtils.theme.moves }

        // Two lights that wander behind the name.
        Item {
            anchors { fill: parent; margins: 1 }
            clip: true
            Repeater {
                model: [{ hue: UiUtils.theme.accent, x: 60, y: -190, to: 260, time: 9000 }, { hue: "#a78bfa", x: 330, y: 60, to: 80, time: 12000 }]
                Canvas {
                    id: light
                    required property var modelData
                    width: 420
                    height: 420
                    x: modelData.x
                    y: modelData.y
                    opacity: 0.30
                    onPaint: {
                        const c = getContext("2d")
                        const g = c.createRadialGradient(210, 210, 0, 210, 210, 210)
                        const k = Qt.color(modelData.hue)
                        g.addColorStop(0, Qt.alpha(k, 0.9))
                        g.addColorStop(0.5, Qt.alpha(k, 0.28))
                        g.addColorStop(1, Qt.alpha(k, 0))
                        c.fillStyle = g
                        c.fillRect(0, 0, 420, 420)
                    }
                    SequentialAnimation {
                        running: UiUtils.theme.moves
                        loops: Animation.Infinite
                        XAnimator { target: light; from: light.modelData.x; to: light.modelData.to; duration: light.modelData.time; easing.type: Easing.InOutSine }
                        XAnimator { target: light; from: light.modelData.to; to: light.modelData.x; duration: light.modelData.time; easing.type: Easing.InOutSine }
                    }
                }
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 62
            spacing: 14
            Image {
                id: icon
                anchors.horizontalCenter: parent.horizontalCenter
                width: 104
                height: 104
                source: "qrc:/pics/favor-cut.svg"
                sourceSize: Qt.size(208, 208)
                ScaleAnimator { target: icon; from: 0.82; to: 1; duration: 620; easing.type: Easing.OutBack; running: UiUtils.theme.moves }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: KI18n.i18n("Favor Cut")
                color: UiUtils.theme.text
                font.pixelSize: 30
                font.weight: Font.Bold
            }
        }

        // ---- what is being done
        Text {
            anchors { left: parent.left; right: parent.right; margins: 40; bottom: track.top; bottomMargin: 12 }
            visible: !splash.asks || splash.answered
            horizontalAlignment: Text.AlignHCenter
            text: splash.working
            color: UiUtils.theme.dim
            font.pixelSize: 12
            elide: Text.ElideMiddle
        }
        Rectangle {
            id: track
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 52 }
            visible: !splash.asks || splash.answered
            width: 260
            height: 3
            radius: 1.5
            color: Qt.alpha(UiUtils.theme.text, 0.12)
            clip: true
            Rectangle {
                id: runner
                width: UiUtils.theme.moves ? 90 : track.width
                height: 3
                radius: 1.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.alpha(UiUtils.theme.accent, 0) }
                    GradientStop { position: 0.5; color: UiUtils.theme.accent }
                    GradientStop { position: 1; color: Qt.alpha(UiUtils.theme.accent, 0) }
                }
                XAnimator { target: runner; from: -90; to: 260; duration: 1300; loops: Animation.Infinite; running: UiUtils.theme.moves; easing.type: Easing.InOutQuad }
            }
        }

        // ---- a question before the start
        Column {
            anchors { left: parent.left; right: parent.right; margins: 32; bottom: parent.bottom; bottomMargin: 46 }
            visible: splash.asks && !splash.answered
            spacing: 14
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: splash.crashRecovery ? KI18n.i18n("Favor Cut crashed on last start.") : KI18n.i18n("Favor Cut has been updated")
                color: splash.crashRecovery ? UiUtils.theme.danger : UiUtils.theme.dim
                font.pixelSize: 13
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                Push {
                    text: splash.crashRecovery ? KI18n.i18n("Reset Configuration") : KI18n.i18n("What's New")
                    onClicked: {
                        if (!splash.crashRecovery) {
                            splash.openLink("https://favorcut.pp.ua/")
                            return
                        }
                        splash.answered = true
                        splash.working = KI18n.i18n("Starting…")
                        splash.resetConfig()
                    }
                }
                Push {
                    strong: true
                    text: splash.crashRecovery ? KI18n.i18n("Start Normally") : KI18n.i18n("Continue")
                    onClicked: splash.go()
                }
            }
        }
        Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 16 }
            text: KI18n.i18n("Made from Kdenlive") + " " + splash.version
            color: UiUtils.theme.faint
            font.pixelSize: 11
        }
    }
}
