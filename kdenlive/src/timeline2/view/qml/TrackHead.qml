/*
    SPDX-FileCopyrightText: 2013-2016 Meltytech LLC
    SPDX-FileCopyrightText: 2013-2016 Dan Dennedy <dan@dennedy.org>

    SPDX-License-Identifier: GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

pragma ComponentBehavior: Bound

import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Shapes

import org.kde.ki18n

import org.kde.kdenlive as K


Rectangle {
    id: trackHeadRoot
    required property K.TimelineController timeline
    required property K.TimelineItemModel controller
    required property string trackName
    required property string effectNames
    required property bool isStackEnabled
    required property bool isDisabled
    required property bool collapsed
    required property int isComposite
    required property bool isLocked
    required property bool isActive
    required property bool isAudio
    required property bool showAudioRecord
    required property bool current
    required property int trackId
    required property string trackTag
    required property int thumbsFormat
    required property int collapsedHeight
    required property int trackTagWidth
    readonly property int resizeInProgress: trimInMouseArea.pressed
    border.width: 1

    signal showHeaderMenu()
    signal showTargetMenu(int ix)
    signal autofitTrackHeight()
    signal handBackFocus()

    SystemPalette { id: activePalette }

    function editName() {
        nameEdit.visible = true
        nameEdit.focus = true
        nameEdit.selectAll()
    }

    function animateLock() {
        flashLock.restart();
    }
    
    onShowAudioRecordChanged: {
        if (showAudioRecord && trackHeadRoot.height < 2 * trackHeadRoot.collapsedHeight + Math.ceil(K.UiUtils.baseSizeMedium/3)) {
            // Ensure trackheight is large enough to have the vu-meter visible
            timeline.adjustTrackHeight(trackHeadRoot.trackId, 2 * trackHeadRoot.collapsedHeight + Math.ceil(K.UiUtils.baseSizeMedium/3))
        }
    }

    //border.color: selected? 'red' : 'transparent'
    //border.width: selected? 1 : 0
    clip: true
    state: 'normal'
    states: [
        State {
            name: 'current'
            when: trackHeadRoot.current
            PropertyChanges {
                trackHeadRoot.color: showAudioRecord ? Qt.tint(getTrackColor(isAudio, true), Qt.rgba(1, 0, 0, 0.16)) : selectedTrackColor
            }
        },
        State {
            when: !trackHeadRoot.current
            name: 'normal'
            PropertyChanges {
                trackHeadRoot.color: showAudioRecord ? Qt.tint(getTrackColor(isAudio, true), Qt.rgba(1, 0, 0, 0.16)) : getTrackColor(isAudio, true)
            }
        }
    ]

    readonly property var theme: K.UiUtils.theme

    /// A sign drawn in one line, with a plate that comes under the pointer.
    component HeadButton: Item {
        id: head
        property string path
        property bool on: false
        property color lit: trackHeadRoot.theme.accent
        property color ink: on ? lit : headMouse.containsMouse ? trackHeadRoot.theme.text : trackHeadRoot.theme.dim
        property real turn: 0
        readonly property alias hovered: headMouse.containsMouse
        signal clicked()
        width: trackHeadRoot.collapsedHeight
        height: trackHeadRoot.collapsedHeight
        Behavior on ink { enabled: K.UiUtils.animations; ColorAnimation { duration: 140 } }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 6
            color: head.on ? Qt.rgba(head.lit.r, head.lit.g, head.lit.b, 0.16) : trackHeadRoot.theme.hover
            opacity: head.on || headMouse.containsMouse ? 1 : 0
            Behavior on opacity { enabled: K.UiUtils.animations; NumberAnimation { duration: 140 } }
        }
        Shape {
            width: 16
            height: 16
            anchors.centerIn: parent
            rotation: head.turn
            scale: (headMouse.pressed ? 0.84 : 1) * Math.min(1.15, head.width / 22)
            preferredRendererType: Shape.CurveRenderer
            Behavior on rotation { enabled: K.UiUtils.animations; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on scale { enabled: K.UiUtils.animations; NumberAnimation { duration: 90 } }
            ShapePath {
                strokeColor: head.ink
                strokeWidth: 1.4
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: head.path }
            }
        }
        MouseArea {
            id: headMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: head.clicked()
        }
    }

    Rectangle {
        // The light at the edge of the track that is worked on
        id: edge
        width: 2.5
        radius: 1.25
        height: trackHeadRoot.current ? parent.height - 8 : 0
        anchors.right: parent.right
        anchors.rightMargin: 1
        anchors.verticalCenter: parent.verticalCenter
        color: trackHeadRoot.theme.accent
        Behavior on height { enabled: K.UiUtils.animations; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        Rectangle {
            anchors.right: parent.left
            height: parent.height
            width: 26
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: Qt.rgba(edge.color.r, edge.color.g, edge.color.b, 0.22) }
            }
        }
    }

    K.TrackLevel {
        // Seen when the head is wide and tall enough to keep it apart from the buttons
        z: 2
        trackId: trackHeadRoot.trackId
        visible: trackHeadRoot.isAudio && !trackHeadRoot.isDisabled && !trackHeadRoot.showAudioRecord && trackHeadRoot.width > 100
        width: 7
        height: parent.height - 8
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 6
    }

    MouseArea {
        id: headerMouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: mouse => {
            trackHeadRoot.timeline.activeTrack = trackHeadRoot.trackId
            if (mouse.button === Qt.RightButton) {
                trackHeadRoot.showHeaderMenu()
            }
        }
        onClicked: mouse => {
            console.log('TRACK ID: ', trackHeadRoot.trackId)
            parent.forceActiveFocus()
            nameEdit.visible = false
            if (mouse.button === Qt.LeftButton) {
                trackHeadRoot.timeline.showTrackAsset(trackHeadRoot.trackId)
            }
        }
    }
    Label {
        id: trackTarget
        property color bgColor: 'grey'
        font: K.UiUtils.smallestReadableFont
        color: trackHeadRoot.timeline.targetTextColor
        background: Rectangle {
            color: trackTarget.bgColor
            radius: 2
        }
        width: text.length > 0 ? 1.5 * K.UiUtils.baseSizeMedium : 4
        height: trackHeadRoot.height
        verticalAlignment: Text.AlignTop
        horizontalAlignment: Text.AlignHCenter
        visible: trackHeadRoot.isAudio ? trackHeadRoot.timeline.hasAudioTarget > 0 : trackHeadRoot.timeline.hasVideoTarget
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 1

        MouseArea {
            id: targetArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button == Qt.RightButton) {
                    if (trackHeadRoot.isAudio) {
                        trackHeadRoot.showTargetMenu(trackHeadRoot.trackId)
                    } else {
                        trackHeadRoot.showHeaderMenu()
                    }
                }
                else {
                    if (trackHeadRoot.isAudio) {
                        trackHeadRoot.timeline.switchAudioTarget(trackHeadRoot.trackId);
                    } else {
                        if (trackHeadRoot.trackId === trackHeadRoot.timeline.videoTarget) {
                            trackHeadRoot.timeline.videoTarget = -1;
                        } else if (trackHeadRoot.timeline.hasVideoTarget) {
                            trackHeadRoot.timeline.videoTarget = trackHeadRoot.trackId;
                        }
                    }
                }
            }
            ToolButton {
                id: targetMouse
                focusPolicy: Qt.NoFocus
                visible: trackHeadRoot.isAudio && trackHeadRoot.timeline.clipTargets > 1 && trackHeadRoot.height > (2 * expandButton.height)
                background: Rectangle {
                    color: Qt.darker(trackTarget.bgColor, 1.5)
                    border.color: activePalette.light
                }
                anchors.bottom: parent.bottom
                width: parent.width
                height: width
                icon.name: "go-down"
                onClicked: {
                    trackHeadRoot.showTargetMenu(trackHeadRoot.trackId)
                }
                ToolTip {
                    visible: targetMouse.hovered
                    font: K.UiUtils.smallestReadableFont
                    text: K.Core.actionText("switch_target_stream")
                }
            }
        }
        ToolTip {
            visible: targetArea.containsMouse && !targetMouse.hovered
            font: K.UiUtils.smallestReadableFont
            text: KI18n.i18n("Click to toggle track as target. Target tracks will receive the inserted clips")
        }
    state:  'normalTarget'
    states: [
        State {
            name: 'target'
            when: (trackHeadRoot.isAudio && trackHeadRoot.timeline.audioTarget.indexOf(trackHeadRoot.trackId) > -1)
                  || (!trackHeadRoot.isAudio && trackHeadRoot.trackId === trackHeadRoot.timeline.videoTarget)
            PropertyChanges {
                trackTarget.bgColor: timeline.targetColor
                trackTarget.text: trackHeadRoot.isAudio ? timeline.audioTargetName(trackHeadRoot.trackId) : ''
            }
        },
        State {
            name: 'inactiveTarget'
            when: (trackHeadRoot.isAudio && trackHeadRoot.timeline.lastAudioTarget.indexOf(trackHeadRoot.trackId) > -1)
                  || (!trackHeadRoot.isAudio && trackHeadRoot.trackId == trackHeadRoot.timeline.lastVideoTarget)
            PropertyChanges {
                trackTarget.opacity: 0.3
                trackTarget.bgColor: activePalette.text
                trackTarget.text: trackHeadRoot.isAudio ? timeline.audioTargetName(trackHeadRoot.trackId) : ''
            }
        },
        State {
            name: 'noTarget'
            when: !trackHeadRoot.isLocked && !trackHeadRoot.isDisabled
            PropertyChanges {
                trackTarget.bgColor: activePalette.base
                trackTarget.text: ''
            }
        }
    ]
    transitions: [
        Transition {
            to: '*'
            ColorAnimation { target: trackTarget; duration: 300 }
        }
    ]
    }
    Item {
        id: trackHeadColumn
        anchors.fill: parent
        anchors.leftMargin: trackTarget.width
        anchors.topMargin: 0

        HeadButton {
            id: expandButton
            property int modifier: 0
            path: "M4.5 6.2 L8 9.8 L11.5 6.2"
            turn: trackHeadRoot.collapsed ? -90 : 0
            onClicked: {
                if (modifier & Qt.ShiftModifier) {
                    // Collapse / expand all tracks
                    trackHeadRoot.timeline.collapseAllTrackHeight(trackHeadRoot.trackId, !trackHeadRoot.collapsed, trackHeadRoot.collapsedHeight)
                } else {
                    if (trackHeadRoot.collapsed) {
                        const newHeight = Math.max(trackHeadRoot.collapsedHeight * 1.5, trackHeadRoot.controller.getTrackProperty(trackHeadRoot.trackId, "kdenlive:trackheight"))
                        trackHeadRoot.controller.setTrackProperty(trackHeadRoot.trackId, "kdenlive:trackheight", newHeight)
                        trackHeadRoot.controller.setTrackProperty(trackHeadRoot.trackId, "kdenlive:collapsed", "0")
                    } else {
                        trackHeadRoot.controller.setTrackProperty(trackHeadRoot.trackId, "kdenlive:collapsed", trackHeadRoot.collapsedHeight)
                    }
                }
                if (trackHeadRoot.timeline.autotrackHeight) {
                    trackHeadRoot.autofitTrackHeight()
                }
            }
            MouseArea {
                // Used to pass modifier state to expand button
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                hoverEnabled: true
                onPressed: mouse => {
                    expandButton.modifier = mouse.modifiers
                    mouse.accepted = false
                }
                onEntered: {
                    trackHeadRoot.timeline.showKeyBinding(KI18n.i18n("<b>Shift</b> to collapse/expand all tracks of the same type (audio/video)"))
                }
                onExited: {
                    trackHeadRoot.timeline.showKeyBinding()
                }
            }
            anchors.left: parent.left
            ToolTip {
                visible: expandButton.hovered
                font: K.UiUtils.smallestReadableFont
                text: trackLabel.visible? KI18n.i18n("Minimize") : KI18n.i18n("Expand")
            }
        }
        Label {
            id: trackLed
            property color bgColor: Qt.darker(trackHeadRoot.color, 0.55)
            anchors.left: expandButton.right
            font: K.UiUtils.smallestReadableFont
            text: trackHeadRoot.trackTag
            color: activePalette.text
            background: Rectangle {
                color: trackLed.bgColor
                radius: 6
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.lighter(trackLed.bgColor, 1.18) }
                    GradientStop { position: 1; color: trackLed.bgColor }
                }
            }
            width: trackHeadRoot.trackTagWidth
            height: trackHeadRoot.collapsedHeight - 2
            y: 1
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            MouseArea {
                id: tagMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    trackHeadRoot.timeline.switchTrackActive(trackHeadRoot.trackId)
                }
            }
            ToolTip {
                visible: tagMouseArea.containsMouse
                font: K.UiUtils.smallestReadableFont
                text: (trackHeadRoot.trackName.length == 0 || miniTrackLabel.visible || trackLabel.visible) ? KI18n.i18n("Click to make track active/inactive. Active tracks will react to editing operations") : trackHeadRoot.trackName
            }
        state:  'normalled'
            states: [
                State {
                    name: 'locked'
                    when: trackHeadRoot.isLocked
                    PropertyChanges {
                        trackLed.bgColor: "#8C3A40"
                    }
                },
                State {
                    name: 'active'
                    when: trackHeadRoot.isActive
                    PropertyChanges {
                        trackLed.bgColor: timeline.targetColor
                        trackLed.color: timeline.targetTextColor
                    }
                },
                State {
                    name: 'inactive'
                    when: !trackHeadRoot.isLocked && !trackHeadRoot.isActive
                    PropertyChanges {
                        trackLed.bgColor: Qt.darker(trackHeadRoot.color, 0.55)
                    }
                }
            ]
            transitions: [
                Transition {
                    to: '*'
                    ColorAnimation { target: trackLed; duration: 300 }
                }
            ]
        }
        Label {
            // Debug: trackId
            anchors.left: trackLed.right
            background: Rectangle {
                color: 'magenta'
            }
            anchors.leftMargin: 2
            width: trackHeadRoot.trackTagWidth * 2
            height: trackHeadRoot.collapsedHeight - 2
            y: 1
            text: trackHeadRoot.trackId
            elide: Text.ElideRight
            font: K.UiUtils.smallestReadableFont
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            visible: K.KdenliveSettings.uiDebugMode
        }
        Label {
            id: miniTrackLabel
            anchors.left: trackLed.right
            anchors.top: parent.top
            anchors.leftMargin: 2
            height: trackLed.height
            width: buttonsRow.x - x
            text: trackHeadRoot.trackName
            elide: Text.ElideRight
            font: K.UiUtils.smallestReadableFont
            color: activePalette.text
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            visible: !trackLabel.visible && trackHeadRoot.width > (trackTarget.width + expandButton.width + trackLed.width + (4 * muteButton.width) + 4)
        }
        Row {
            id: buttonsRow
            width: childrenRect.width
            x: Math.max(2 * trackHeadRoot.collapsedHeight + 2, parent.width - width - 15)
            spacing: 0
            HeadButton {
                id: effectButton
                visible: trackHeadRoot.effectNames != ''
                path: "M3 13 L9.5 6.5 M11.5 2.5 V5.5 M10 4 H13 M13 8 V10 M12 9 H14 M6 3 V5 M5 4 H7"
                on: trackHeadRoot.isStackEnabled
                lit: trackHeadRoot.theme.accent
                onClicked: {
                    trackHeadRoot.timeline.showTrackAsset(trackHeadRoot.trackId)
                    trackHeadRoot.controller.setTrackStackEnabled(trackHeadRoot.trackId, !trackHeadRoot.isStackEnabled)
                }
                ToolTip {
                    visible: effectButton.hovered
                    font: K.UiUtils.smallestReadableFont
                    text: effectButton.enabled ? (trackHeadRoot.isStackEnabled ? KI18n.i18n("Disable track effects"): KI18n.i18n("Enable track effects"))
                                  : KI18n.i18n("Toggle track effects");
                }
            }
            HeadButton {
                id: muteButton
                property int modifier: 0
                // An eye, or a loudspeaker; crossed out in red while the track is off
                path: trackHeadRoot.isAudio
                    ? (trackHeadRoot.isDisabled ? "M3 6.2 H5.2 L8.4 3.4 V12.6 L5.2 9.8 H3 Z M11 6.4 L14 9.6 M14 6.4 L11 9.6"
                                                : "M3 6.2 H5.2 L8.4 3.4 V12.6 L5.2 9.8 H3 Z M10.6 6 Q12 8 10.6 10 M12.6 4.4 Q15 8 12.6 11.6")
                    : (trackHeadRoot.isDisabled ? "M1.8 8 Q8 1.6 14.2 8 Q8 14.4 1.8 8 Z M3 13.4 L13 2.6"
                                                : "M1.8 8 Q8 1.6 14.2 8 Q8 14.4 1.8 8 Z M6 8 A2 2 0 1 0 10 8 A2 2 0 1 0 6 8")
                on: trackHeadRoot.isDisabled
                lit: "#F87171"
                onClicked: trackHeadRoot.timeline.hideTrack(trackHeadRoot.trackId, trackHeadRoot.isDisabled, modifier & Qt.ShiftModifier)
                MouseArea {
                    // Used to pass modifier state to expand button
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    hoverEnabled: true
                    onPressed: mouse => {
                        muteButton.modifier = mouse.modifiers
                        mouse.accepted = false
                    }
                    onEntered: {
                        trackHeadRoot.timeline.showKeyBinding(KI18n.i18n("<b>Shift</b> to show/hide all tracks of the same type (audio/video)"))
                    }
                    onExited: {
                        trackHeadRoot.timeline.showKeyBinding()
                    }
                }
                ToolTip {
                    visible: muteButton.hovered
                    font: K.UiUtils.smallestReadableFont
                    text: trackHeadRoot.isAudio ? (trackHeadRoot.isDisabled? KI18n.i18n("Unmute") : KI18n.i18n("Mute"))
                                  : (trackHeadRoot.isDisabled? KI18n.i18n("Show") : KI18n.i18n("Hide"))
                }
            }

            HeadButton {
                id: lockButton
                path: trackHeadRoot.isLocked ? "M4 7.4 H12 V13 H4 Z M5.4 7.4 V5.4 A2.6 2.6 0 0 1 10.6 5.4 V7.4"
                                             : "M4 7.4 H12 V13 H4 Z M5.4 7.4 V5 A2.6 2.6 0 0 1 10.4 4"
                on: trackHeadRoot.isLocked
                lit: "#FBBF24"
                onClicked: trackHeadRoot.controller.setTrackLockedState(trackHeadRoot.trackId, !trackHeadRoot.isLocked)
                ToolTip {
                    visible: lockButton.hovered
                    font: K.UiUtils.smallestReadableFont
                    text: trackHeadRoot.isLocked ? KI18n.i18n("Unlock track") : KI18n.i18n("Lock track")
                }
                SequentialAnimation {
                    id: flashLock
                    loops: 3
                    ParallelAnimation {
                        ScaleAnimator {target: lockButton; from: 1; to: 1.2; duration: 120}
                    }
                    ParallelAnimation {
                        ScaleAnimator {target: lockButton; from: 1.6; to: 1; duration: 120}
                    }
                }
            }
        }
        Item {
            id: recLayout
            y: trackHeadRoot.collapsedHeight + 4
            anchors.left: trackHeadColumn.left
            anchors.right: trackHeadColumn.right
            anchors.margins: 2
            height: trackHeadRoot.showAudioRecord ? trackHeadRoot.collapsedHeight - 4 : 0
            Loader {
                id: audioVuMeter
                asynchronous: true 
                anchors.fill: parent
                visible: trackHeadRoot.showAudioRecord && (trackHeadRoot.height >= 2 * trackHeadRoot.collapsedHeight + Math.ceil(K.UiUtils.baseSizeMedium/3))
                active: trackHeadRoot.isAudio && trackHeadRoot.showAudioRecord
                sourceComponent: AudioRecordingControls {
                    trackId: trackHeadRoot.trackId
                    timeline: trackHeadRoot.timeline
                    audiorec: K.Core.audioCapture
                    isLocked: trackHeadRoot.isLocked
                }
            }
        }
        Item {
            id: nameEditContainer
            anchors.bottom: trackHeadColumn.bottom
            anchors.left: trackHeadColumn.left
            anchors.right: trackHeadColumn.right
            anchors.margins: 2
            anchors.rightMargin: 2
            height: nameEdit.height
            Rectangle {
                id: trackLabel
                color: 'transparent'
                radius: 2
                anchors.fill: parent
                border.color: trackNameMouseArea.containsMouse ? activePalette.highlight : 'transparent'
                visible: (trackHeadRoot.height >= trackLabel.height + muteButton.height + resizer.height + recLayout.height)
                MouseArea {
                    id: trackNameMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    propagateComposedEvents: true
                    cursorShape: Qt.IBeamCursor
                    onDoubleClicked: trackHeadRoot.editName()
                    onClicked: {
                        trackHeadRoot.timeline.showTrackAsset(trackHeadRoot.trackId)
                        trackHeadRoot.timeline.activeTrack = trackHeadRoot.trackId
                        trackHeadRoot.focus = true
                    }
                }
                Label {
                    text: trackHeadRoot.trackName
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    elide: Qt.ElideRight
                    font: K.UiUtils.smallestReadableFont
                    color: activePalette.text
                }
                Label {
                    id: placeHolder
                    visible: trackHeadRoot.trackName == ''
                    enabled: false
                    opacity: trackNameMouseArea.containsMouse ? 1 : 0.55
                    Behavior on opacity { enabled: K.UiUtils.animations; NumberAnimation { duration: 140 } }
                    text: trackNameMouseArea.containsMouse ? KI18n.i18n("Edit track name")
                        : trackHeadRoot.isAudio ? KI18n.i18nc("name of a track, %1 is its number", "Audio %1", trackHeadRoot.trackTag.substring(1))
                                                : KI18n.i18nc("name of a track, %1 is its number", "Video %1", trackHeadRoot.trackTag.substring(1))
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    elide: Qt.ElideRight
                    font: K.UiUtils.smallestReadableFont
                    color: activePalette.text
                }
                TextField {
                    id: nameEdit
                    visible: false
                    width: parent.width
                    text: trackHeadRoot.trackName
                    font: K.UiUtils.smallestReadableFont
                    color: activePalette.text
                    background: Rectangle {
                        radius: 2
                        color: activePalette.window
                        anchors.fill: parent
                    }
                    /*style: TextFieldStyle {
                        padding.top:0
                        padding.bottom: 0
                        background: Rectangle {
                            radius: 2
                            color: activePalette.window
                            anchors.fill: parent
                        }
                    }*/
                    onEditingFinished: {
                        trackHeadRoot.controller.setTrackName(trackHeadRoot.trackId, text)
                        trackHeadRoot.handBackFocus()
                        visible = false
                    }
                }
            }
        }
    }
    Rectangle {
            id: resizer
            height: Math.round(K.UiUtils.baseSizeMedium/3)
            color: 'red'
            opacity: 0
            Drag.active: trimInMouseArea.drag.active
            Drag.proposedAction: Qt.MoveAction
            width: trackHeadRoot.width
            y: trackHeadRoot.height - height

            MouseArea {
                id: trimInMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.SizeVerCursor
                drag.target: parent
                drag.axis: Drag.YAxis
                drag.minimumY: trackHeadRoot.collapsedHeight - resizer.height
                property double startY
                property double originalY
                drag.smoothed: false
                property bool dragStarted: false

                onPressed: {
                    dragStarted = false
                    startY = mapToItem(null, x, y).y
                    originalY = trackHeadRoot.height // reusing originalX to accumulate delta for bubble help
                }
                onReleased: mouse => {
                    if (!trimInMouseArea.containsMouse) {
                        parent.opacity = 0
                    }
                    if (mouse.modifiers & Qt.ShiftModifier && dragStarted) {
                        trackHeadRoot.timeline.adjustAllTrackHeight(trackHeadRoot.trackId, trackHeadRoot.height)
                    }
                }
                onEntered: parent.opacity = 0.3
                onExited: parent.opacity = 0
                onDoubleClicked: mouse => {
                    trackHeadRoot.timeline.defaultTrackHeight(mouse.modifiers & Qt.ShiftModifier ? -1 : trackHeadRoot.trackId)
                }
                onPositionChanged: mouse=> {
                    if (mouse.buttons === Qt.LeftButton) {
                        parent.opacity = 0.5
                        if (!dragStarted && Math.abs(mapToItem(null, x, y).y - startY) > 2) {
                            dragStarted = true
                        }
                        let newHeight = Math.round(originalY + (mapToItem(null, x, y).y - startY))
                        newHeight =  Math.max(trackHeadRoot.collapsedHeight, newHeight)
                        if (newHeight == trackHeadRoot.collapsedHeight) {
                            trackHeadRoot.controller.setTrackProperty(trackHeadRoot.trackId, "kdenlive:collapsed", trackHeadRoot.collapsedHeight)
                        } else {
                            trackHeadRoot.controller.setTrackProperty(trackHeadRoot.trackId, "kdenlive:trackheight", newHeight)
                            trackHeadRoot.controller.setTrackProperty(trackHeadRoot.trackId, "kdenlive:collapsed", "0")
                        }
                    }
                }
            }
        }
    DropArea { //Drop area for tracks
        anchors.fill: trackHeadRoot
        anchors.bottomMargin: resizer.height
        keys: ['kdenlive/effect']
        property string dropData
        property string dropSource
        onEntered: drag => {
            dropData = drag.getDataAsString('kdenlive/effect')
            dropSource = drag.getDataAsString('kdenlive/effectsource')
            drag.acceptProposedAction()
        }
        onDropped: drag => {
            console.log("Add effect: ", dropData)
            if (dropSource == '') {
                // drop from effects list
                trackHeadRoot.controller.addTrackEffect(trackHeadRoot.trackId, dropData);
            } else {
                trackHeadRoot.controller.copyTrackEffect(trackHeadRoot.trackId, dropSource);
            }
            drag.acceptProposedAction()
        }
    }
}

