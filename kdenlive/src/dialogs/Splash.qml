/*
    SPDX-FileCopyrightText: 2017 Nicolas Carion
    SPDX-FileCopyrightText: 2025 Jean-Baptiste Mardelle <jb@kdenlive.org>
    SPDX-FileCopyrightText: 2026 FavorOS

    SPDX-License-Identifier: GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

// The start window of Favor Cut: the films as cards with the picture they were left at, and a sheet for a new one.

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes
import QtQuick.Window

import org.kde.ki18n

Window {
    id: splash
    property string version
    property var urls: []
    property var fileNames: []
    property var profileIds: []
    property var profileNames: []
    property bool firstRun: false
    property bool crashRecovery: false
    property bool actionsEnabled: false
    property bool wasUpgraded: false
    property bool palFps: true
    property bool sheet: firstRun
    property string find: ""
    property bool leaving: false
    property string working: ""

    signal openBlank()
    signal openOtherFile()
    signal closeApp()
    signal switchPalette(bool dark)
    signal openFile(string url)
    signal openLink(string url)
    signal firstStart(string resolution, string fps, bool interlaced, int vTracks, int aTracks)
    signal openTemplate(string templateId)
    signal showWelcome(bool show)
    signal resetConfig()
    signal clearHistory()
    signal clearProfiles()
    signal forgetFile(string url)
    signal forgetProfile(string id)

    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: KI18n.i18n("Favor Cut")
    width: Math.min(1160, Screen.width - 40)
    height: Math.min(720, Screen.height - 40)

    ListModel { id: films }

    function updateFilm(ix, cover, about, date, there) {
        if (ix < films.count)
            films.set(ix, { cover: cover, about: about, date: date, there: there })
    }
    function hideWindow() { splash.visible = false }
    function fade() { leaving = true }
    function enableActions() { actionsEnabled = true }
    function displayProgress(message) { working = message }
    function open(url) {
        if (!actionsEnabled || leaving)
            return
        leaving = true
        splash.openFile(url)
    }
    function create() {
        if (!actionsEnabled || leaving)
            return
        const s = shapes.model[shapes.current].sizes[sizes.current]
        const gcd = (a, b) => b ? gcd(b, a % b) : a
        const d = gcd(s.w, s.h)
        splash.firstStart([s.w, s.h, 709, 1, 1, s.w / d, s.h / d].join("x"), speeds.model[speeds.current].value, false, 2, 2)
        splash.hide()
    }

    onClosing: function(close) {
        close.accepted = true
        splash.closeApp()
    }

    Component.onCompleted: {
        for (let i = 0; i < fileNames.length; i++)
            films.append({ url: urls[i], name: fileNames[i].replace(/\.kdenlive$/, ""), cover: "", about: "", date: "", there: true })
        splash.x = Math.round((Screen.width - splash.width) / 2)
        splash.y = Math.round((Screen.height - splash.height) / 2)
        content.forceActiveFocus()
        content.born = true
    }

    // ---- small parts ----------------------------------------------------------------------------------------------

    component Words: Text {
        color: UiUtils.theme.text
        elide: Text.ElideRight
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    component Sign: Shape {
        id: sign
        property string path
        property color line: UiUtils.theme.text
        property real thick: 1.7
        width: 20
        height: 20
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: sign.line
            strokeWidth: sign.thick
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: sign.path }
        }
    }

    component Push: AbstractButton {
        id: push
        property bool strong: false
        property string sign
        implicitHeight: 40
        implicitWidth: row.implicitWidth + 32
        hoverEnabled: true
        focusPolicy: Qt.TabFocus
        scale: down ? 0.97 : 1
        opacity: enabled ? 1 : 0.5
        Behavior on scale { NumberAnimation { duration: UiUtils.theme.fast; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: UiUtils.theme.fast } }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        background: Rectangle {
            radius: 10
            color: push.strong ? (push.hovered ? Qt.lighter(UiUtils.theme.accent, 1.12) : UiUtils.theme.accent)
                               : push.hovered ? UiUtils.theme.hover : UiUtils.theme.raised
            border.width: push.visualFocus ? 2 : 1
            border.color: push.visualFocus ? UiUtils.theme.accent : push.strong ? "transparent" : UiUtils.theme.border
            Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } }
        }
        contentItem: Item {
            Row {
                id: row
                anchors.verticalCenter: parent.verticalCenter
                x: (parent.width - width) / 2
                spacing: 10
                Sign {
                    visible: push.sign !== ""
                    path: push.sign
                    line: push.strong ? UiUtils.theme.onAccent : UiUtils.theme.text
                }
                Words {
                    anchors.verticalCenter: parent.verticalCenter
                    text: push.text
                    font.weight: Font.DemiBold
                    color: push.strong ? UiUtils.theme.onAccent : UiUtils.theme.text
                }
            }
        }
    }

    // One of a few, with a light that slides to it.
    component Choice: Item {
        id: choice
        property var model: []
        property int current: 0
        implicitHeight: 38
        onModelChanged: if (current >= model.length) current = 0
        Rectangle { anchors.fill: parent; radius: 10; color: UiUtils.theme.field; border.color: UiUtils.theme.border }
        Rectangle {
            readonly property real each: (choice.width - 6) / Math.max(1, choice.model.length)
            x: 3 + each * choice.current
            y: 3
            width: each
            height: parent.height - 6
            radius: 8
            color: Qt.alpha(UiUtils.theme.accent, 0.34)
            border.color: Qt.alpha(UiUtils.theme.accent, 0.7)
            Behavior on x { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
        }
        Row {
            anchors.fill: parent
            anchors.margins: 3
            Repeater {
                model: choice.model
                Item {
                    id: one
                    required property var modelData
                    required property int index
                    width: (choice.width - 6) / choice.model.length
                    height: parent.height
                    Words {
                        anchors.fill: parent
                        anchors.margins: 2
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 9
                        text: one.modelData.name
                        font.weight: one.index === choice.current ? Font.DemiBold : Font.Normal
                        color: one.index === choice.current || over.hovered ? UiUtils.theme.text : UiUtils.theme.dim
                        Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } }
                    }
                    HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: choice.current = one.index }
                }
            }
        }
    }

    // ---- the window -----------------------------------------------------------------------------------------------

    Rectangle {
        id: content
        property bool born: false
        anchors.fill: parent
        radius: 16
        color: UiUtils.theme.window
        clip: true
        focus: true
        opacity: born && !splash.leaving ? 1 : splash.leaving && splash.working !== "" ? 1 : 0
        scale: born ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: UiUtils.theme.calm * 1.4; easing.type: Easing.OutCubic } }

        Keys.onEscapePressed: {
            if (splash.sheet && !splash.firstRun)
                splash.sheet = false
            else if (splash.firstRun)
                splash.create()
            else
                splash.openBlank()
        }
        Keys.onReturnPressed: splash.sheet ? splash.create() : grid.enter()
        Keys.onEnterPressed: splash.sheet ? splash.create() : grid.enter()
        Keys.onPressed: function(e) {
            if (splash.sheet)
                return
            const step = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -grid.across, [Qt.Key_Down]: grid.across }[e.key]
            if (step !== undefined) {
                grid.currentIndex = Math.max(0, Math.min(grid.count - 1, grid.currentIndex + step))
                e.accepted = true
            } else if (e.text.length === 1 && e.text > " " && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) {
                // Typing looks for a film.
                search.forceActiveFocus()
                search.text += e.text
                e.accepted = true
            }
        }
        Shortcut { sequences: [StandardKey.Quit]; onActivated: splash.closeApp() }
        Shortcut { sequences: [StandardKey.Open]; onActivated: splash.openOtherFile() }
        Shortcut { sequences: [StandardKey.New]; onActivated: splash.sheet = true }

        // Slow lights behind everything.
        Repeater {
            model: [{ c: "#C026D3", x: -0.10, y: -0.35, s: 0.75, t: 17000 }, { c: "#4F46E5", x: 0.55, y: -0.55, s: 0.85, t: 23000 }, { c: UiUtils.theme.accent, x: 0.05, y: 0.55, s: 0.6, t: 29000 }]
            Shape {
                id: light
                required property var modelData
                property real drift: 0
                // The whole window with its round corners; only the light in it moves.
                readonly property real far: content.width * modelData.s / 2
                anchors.fill: parent
                opacity: 0.20
                ShapePath {
                    strokeColor: "transparent"
                    fillGradient: RadialGradient {
                        centerX: content.width * light.modelData.x + light.far + Math.sin(light.drift * 2 * Math.PI) * 60
                        centerY: content.height * light.modelData.y + light.far + Math.cos(light.drift * 2 * Math.PI) * 40
                        focalX: centerX; focalY: centerY; centerRadius: light.far
                        GradientStop { position: 0; color: light.modelData.c }
                        GradientStop { position: 0.5; color: Qt.alpha(light.modelData.c, 0.35) }
                        GradientStop { position: 1; color: "transparent" }
                    }
                    PathRectangle { width: content.width; height: content.height; radius: 16 }
                }
                NumberAnimation on drift {
                    running: UiUtils.theme.moves && splash.visible && splash.active
                    from: 0; to: 1; duration: light.modelData.t; loops: Animation.Infinite
                }
            }
        }

        DragHandler {
            target: null
            grabPermissions: PointerHandler.CanTakeOverFromAnything
            onActiveChanged: if (active) splash.startSystemMove()
        }

        // ---- left: who we are and what can be done
        Item {
            id: side
            width: 264
            height: parent.height
            Rectangle { anchors.fill: parent; color: Qt.alpha(UiUtils.theme.panel, 0.55); topLeftRadius: 16; bottomLeftRadius: 16 }
            Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: UiUtils.theme.border; opacity: 0.6 }
            Column {
                x: 24
                y: 30
                width: parent.width - 48
                spacing: 12
                Image {
                    source: "qrc:/pics/favor-cut.svg"
                    sourceSize: Qt.size(144, 144)
                    width: 72
                    height: 72
                    scale: content.born ? 1 : 0.6
                    rotation: content.born ? 0 : -14
                    Behavior on scale { NumberAnimation { duration: UiUtils.theme.calm * 2.2; easing.type: Easing.OutBack } }
                    Behavior on rotation { NumberAnimation { duration: UiUtils.theme.calm * 2.2; easing.type: Easing.OutBack } }
                }
                Words { width: parent.width; text: KI18n.i18n("Favor Cut"); font.pixelSize: 24; font.weight: Font.Bold }
                Item { width: 1; height: 10 }
                Push {
                    width: parent.width
                    strong: true
                    enabled: splash.actionsEnabled && splash.working === ""
                    text: KI18n.i18n("New Project")
                    sign: "M10 4 V16 M4 10 H16"
                    onClicked: splash.sheet = true
                }
                Push {
                    width: parent.width
                    enabled: splash.actionsEnabled && splash.working === ""
                    text: KI18n.i18n("Open Project…")
                    sign: "M2.5 15.5 V5 H8 L10 7 H17.5 V15.5 Z"
                    onClicked: splash.openOtherFile()
                }
            }
            Column {
                x: 24
                width: parent.width - 48
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 22
                spacing: 8
                AbstractButton {
                    id: show
                    width: parent.width
                    height: 26
                    checkable: true
                    checked: true
                    hoverEnabled: true
                    onToggled: splash.showWelcome(checked)
                    background: null
                    contentItem: Item {
                        Rectangle {
                            id: track
                            width: 34; height: 20; radius: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: show.checked ? UiUtils.theme.accent : UiUtils.theme.press
                            border.color: show.visualFocus ? UiUtils.theme.text : "transparent"
                            Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } }
                            Rectangle {
                                x: show.checked ? 16 : 2
                                y: 2; width: 16; height: 16; radius: 8
                                color: "white"
                                Behavior on x { NumberAnimation { duration: UiUtils.theme.fast; easing.type: Easing.OutCubic } }
                            }
                        }
                        Words {
                            anchors { left: track.right; leftMargin: 10; right: parent.right; verticalCenter: parent.verticalCenter }
                            text: KI18n.i18n("Show on Startup")
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: 9
                            color: show.hovered ? UiUtils.theme.text : UiUtils.theme.dim
                        }
                    }
                }
                Words { width: parent.width; text: KI18n.i18n("Made from Kdenlive") + " " + splash.version; font.pixelSize: 11; color: UiUtils.theme.faint }
            }
        }

        // ---- right: the films
        Item {
            id: right
            anchors { left: side.right; right: parent.right; top: parent.top; bottom: parent.bottom }
            enabled: splash.actionsEnabled && !splash.leaving && splash.working === ""
            opacity: splash.sheet ? 0 : 1
            visible: opacity > 0
            transform: Translate { x: splash.sheet ? -40 : 0; Behavior on x { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } }

            Words { id: title; x: 28; y: 30; text: KI18n.i18n("Projects"); font.pixelSize: 22; font.weight: Font.Bold }

            TextField {
                id: search
                anchors { right: parent.right; rightMargin: 72; verticalCenter: title.verticalCenter }
                width: activeFocus || text !== "" ? 260 : 180
                height: 36
                leftPadding: 36
                visible: films.count > 0
                color: UiUtils.theme.text
                placeholderText: KI18n.i18n("Search")
                placeholderTextColor: UiUtils.theme.faint
                selectionColor: UiUtils.theme.accent
                font.pixelSize: 13
                onTextChanged: { splash.find = text.toLowerCase(); grid.fill() }
                Keys.onEscapePressed: { text = ""; content.forceActiveFocus() }
                Keys.onReturnPressed: grid.enter()
                Keys.onDownPressed: content.forceActiveFocus()
                Behavior on width { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } }
                background: Rectangle {
                    radius: 18
                    color: Qt.alpha(UiUtils.theme.field, 0.8)
                    border.color: search.activeFocus ? UiUtils.theme.accent : UiUtils.theme.border
                    Behavior on border.color { ColorAnimation { duration: UiUtils.theme.fast } }
                    Sign { x: 10; anchors.verticalCenter: parent.verticalCenter; line: UiUtils.theme.dim; path: "M8.5 14 A5.5 5.5 0 1 0 8.5 3 A5.5 5.5 0 1 0 8.5 14 M12.6 12.6 L17 17" }
                }
            }

            GridView {
                id: grid
                readonly property int across: Math.max(2, Math.floor(width / 270))
                anchors { fill: parent; topMargin: 86; leftMargin: 20; rightMargin: 12; bottomMargin: notice.visible ? 84 : 12 }
                cellWidth: Math.floor(width / across)
                cellHeight: Math.round((cellWidth - 16) * 9 / 16) + 66
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: grid.contentHeight > grid.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff }
                model: ListModel { id: seen }
                function fill() {
                    seen.clear()
                    if (splash.find === "")
                        seen.append({ ix: -1 })
                    for (let i = 0; i < films.count; i++)
                        if (films.get(i).name.toLowerCase().includes(splash.find))
                            seen.append({ ix: i })
                    currentIndex = splash.find === "" && films.count > 0 ? 1 : 0
                    positionViewAtBeginning()
                }
                function pick(ix) {
                    if (ix < 0)
                        splash.sheet = true
                    else if (films.get(ix).there)
                        splash.open(films.get(ix).url)
                }
                function enter() {
                    if (currentIndex >= 0 && currentIndex < seen.count)
                        pick(seen.get(currentIndex).ix)
                }
                Component.onCompleted: fill()
                delegate: Item {
                    id: film
                    required property int index
                    required property int ix
                    property real come: 1
                    readonly property var it: ix >= 0 && ix < films.count ? films.get(ix) : null
                    readonly property bool chosen: GridView.isCurrentItem && content.activeFocus
                    width: grid.cellWidth
                    height: grid.cellHeight
                    opacity: come * (it && !it.there ? 0.45 : 1)
                    HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: { grid.currentIndex = film.index; grid.pick(film.ix) } }
                    Item {
                        anchors { fill: parent; margins: 8 }
                        transform: Translate { y: (1 - film.come) * 26 - lift.at * 4 }
                        scale: 0.94 + 0.06 * film.come
                        QtObject { id: lift; property real at: over.hovered ? 1 : 0; Behavior on at { NumberAnimation { duration: UiUtils.theme.fast * 1.4; easing.type: Easing.OutCubic } } }
                        Rectangle {
                            // A glow of the accent under the card.
                            anchors { fill: picture; margins: -5 }
                            radius: 17
                            color: Qt.alpha(UiUtils.theme.accent, 0.20 * lift.at)
                        }
                        Rectangle {
                            id: picture
                            width: parent.width
                            height: Math.round(width * 9 / 16)
                            radius: 12
                            color: film.ix < 0 ? Qt.alpha(UiUtils.theme.raised, 0.65) : "#0B0D14"
                            clip: true
                            Item {
                                // Without a picture: a sky of its own for every name.
                                anchors.fill: parent
                                visible: film.it !== null && film.it.cover === ""
                                Rectangle {
                                    id: sky
                                    anchors.fill: parent
                                    radius: 12
                                    readonly property real hue: film.it ? Array.from(film.it.name).reduce((h, c) => (h * 31 + c.codePointAt(0)) % 360, 7) / 360 : 0
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0; color: Qt.hsla(sky.hue, 0.45, 0.34, 1) }
                                        GradientStop { position: 1; color: Qt.hsla((sky.hue + 0.14) % 1, 0.5, 0.18, 1) }
                                    }
                                }
                                Words {
                                    anchors.centerIn: parent
                                    text: film.it ? film.it.name.charAt(0).toUpperCase() : ""
                                    font.pixelSize: 46
                                    font.weight: Font.Bold
                                    color: Qt.alpha("white", 0.55)
                                }
                            }
                            Image {
                                anchors.fill: parent
                                source: film.it && film.it.cover !== "" ? film.it.cover : ""
                                asynchronous: true
                                cache: false
                                fillMode: Image.PreserveAspectFit
                                opacity: status === Image.Ready ? 1 : 0
                                scale: 1 + 0.05 * lift.at
                                Behavior on opacity { NumberAnimation { duration: UiUtils.theme.calm } }
                            }
                            Item {
                                anchors.fill: parent
                                visible: film.ix < 0
                                Sign {
                                    anchors.centerIn: parent
                                    width: 20; height: 20
                                    scale: 2 + 0.3 * lift.at
                                    rotation: 90 * lift.at
                                    thick: 1.2
                                    line: UiUtils.theme.accent
                                    path: "M10 3 V17 M3 10 H17"
                                }
                            }
                        }
                        Rectangle {
                            // Over the picture: rounds its corners and shows what is chosen.
                            anchors { fill: picture; margins: -3 }
                            radius: 15
                            color: "transparent"
                            border.width: 3
                            border.color: film.chosen ? UiUtils.theme.accent : over.hovered ? Qt.alpha(UiUtils.theme.accent, 0.75) : UiUtils.theme.window
                            Behavior on border.color { ColorAnimation { duration: UiUtils.theme.fast } }
                        }
                        Rectangle {
                            // Takes the film off the list; the file stays.
                            anchors { right: picture.right; top: picture.top; margins: 8 }
                            width: 26; height: 26; radius: 13
                            visible: film.ix >= 0 && opacity > 0
                            opacity: lift.at
                            color: off.hovered ? UiUtils.theme.danger : Qt.alpha("black", 0.6)
                            Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } }
                            Sign { anchors.centerIn: parent; scale: 0.6; line: "white"; path: "M4 4 L16 16 M16 4 L4 16" }
                            HoverHandler { id: off }
                            ToolTip.visible: off.hovered
                            ToolTip.delay: 600
                            ToolTip.text: KI18n.i18n("Remove file from list")
                            TapHandler {
                                gesturePolicy: TapHandler.ReleaseWithinBounds
                                onTapped: {
                                    const ix = film.ix
                                    splash.forgetFile(film.it.url)
                                    seen.remove(film.index)
                                    for (let i = 0; i < seen.count; i++)
                                        if (seen.get(i).ix > ix)
                                            seen.setProperty(i, "ix", seen.get(i).ix - 1)
                                    films.remove(ix)
                                }
                            }
                        }
                        Words {
                            id: name
                            anchors { top: picture.bottom; topMargin: 9; left: parent.left; right: parent.right; leftMargin: 4 }
                            text: film.it ? film.it.name : KI18n.i18n("New Project")
                            font.weight: Font.DemiBold
                        }
                        Words {
                            anchors { top: name.bottom; topMargin: 2; left: name.left; right: parent.right }
                            font.pixelSize: 11
                            color: UiUtils.theme.dim
                            text: !film.it ? "" : !film.it.there ? KI18n.i18n("The file is not there") : over.hovered && film.it.about !== "" ? film.it.about : film.it.date
                        }
                    }
                }
                add: Transition {
                    id: comes
                    SequentialAnimation {
                        PropertyAction { property: "come"; value: 0 }
                        PauseAnimation { duration: UiUtils.theme.moves ? Math.min(12, comes.ViewTransition.index) * 45 : 0 }
                        NumberAnimation { property: "come"; to: 1; duration: UiUtils.theme.calm * 1.4; easing.type: Easing.OutCubic }
                    }
                }
                populate: Transition {
                    id: first
                    SequentialAnimation {
                        PropertyAction { property: "come"; value: 0 }
                        PauseAnimation { duration: UiUtils.theme.moves ? 120 + Math.min(12, first.ViewTransition.index) * 55 : 0 }
                        NumberAnimation { property: "come"; to: 1; duration: UiUtils.theme.calm * 1.6; easing.type: Easing.OutCubic }
                    }
                }
                removeDisplaced: Transition { NumberAnimation { properties: "x,y"; duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } }
                remove: Transition { NumberAnimation { property: "come"; to: 0; duration: UiUtils.theme.fast } }
            }

            Words {
                anchors.centerIn: grid
                visible: seen.count === 0
                text: KI18n.i18n("No project with such a name")
                color: UiUtils.theme.dim
            }
        }

        // ---- right: a new film
        Item {
            id: sheet
            anchors.fill: right
            opacity: splash.sheet ? 1 : 0
            visible: opacity > 0
            enabled: splash.sheet && splash.working === ""
            transform: Translate { x: splash.sheet ? 0 : 60; Behavior on x { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutCubic } }

            Row {
                x: 28
                y: 28
                spacing: 12
                AbstractButton {
                    id: back
                    visible: !splash.firstRun
                    width: 34; height: 34
                    hoverEnabled: true
                    onClicked: { splash.sheet = false; content.forceActiveFocus() }
                    background: Rectangle { radius: 17; color: back.hovered ? UiUtils.theme.hover : UiUtils.theme.raised; Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } } }
                    contentItem: Item { Sign { anchors.centerIn: parent; path: "M12 4.5 L6.5 10 L12 15.5" } }
                }
                Words {
                    anchors.verticalCenter: parent.verticalCenter
                    text: splash.firstRun ? KI18n.i18n("Welcome! What is your first film?") : KI18n.i18n("New Project")
                    font.pixelSize: 22
                    font.weight: Font.Bold
                }
            }

            Column {
                anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 28; rightMargin: 28; topMargin: 92 }
                spacing: 10

                Row {
                    id: shapes
                    property int current: 0
                    property var model: [
                        { name: KI18n.i18n("Wide"), about: KI18n.i18n("Computer and TV"), w: 16, h: 9, sizes: [{ name: "4K", w: 3840, h: 2160 }, { name: "1440p", w: 2560, h: 1440 }, { name: "1080p", w: 1920, h: 1080 }, { name: "720p", w: 1280, h: 720 }] },
                        { name: KI18n.i18n("Vertical"), about: KI18n.i18n("Phone"), w: 9, h: 16, sizes: [{ name: "4K", w: 2160, h: 3840 }, { name: "1440p", w: 1440, h: 2560 }, { name: "1080p", w: 1080, h: 1920 }, { name: "720p", w: 720, h: 1280 }] },
                        { name: KI18n.i18n("Square"), about: KI18n.i18n("Posts"), w: 1, h: 1, sizes: [{ name: "4K", w: 2160, h: 2160 }, { name: "1440p", w: 1440, h: 1440 }, { name: "1080p", w: 1080, h: 1080 }, { name: "720p", w: 720, h: 720 }] },
                        { name: KI18n.i18n("Cinema"), about: KI18n.i18n("Extra wide"), w: 21, h: 9, sizes: [{ name: "4K", w: 5120, h: 2160 }, { name: "1440p", w: 3440, h: 1440 }, { name: "1080p", w: 2560, h: 1080 }, { name: "720p", w: 1720, h: 720 }] }]
                    width: parent.width
                    height: 210
                    spacing: 12
                    Repeater {
                        model: shapes.model
                        Rectangle {
                            id: shape
                            required property var modelData
                            required property int index
                            readonly property bool on: shapes.current === index
                            width: (shapes.width - 36) / 4
                            height: shapes.height
                            radius: 14
                            color: on ? Qt.alpha(UiUtils.theme.accent, 0.16) : at.hovered ? UiUtils.theme.hover : Qt.alpha(UiUtils.theme.raised, 0.7)
                            border.width: on ? 2 : 1
                            border.color: on ? UiUtils.theme.accent : UiUtils.theme.border
                            Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } }
                            HoverHandler { id: at; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: shapes.current = shape.index }
                            Item {
                                width: parent.width
                                height: 138
                                Rectangle {
                                    readonly property real k: Math.min(Math.min(112, shape.width - 36) / shape.modelData.w, 92 / shape.modelData.h)
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: 6
                                    width: shape.modelData.w * k
                                    height: shape.modelData.h * k
                                    radius: 7
                                    scale: shape.on ? 1.08 : at.hovered ? 1.04 : 1
                                    Behavior on scale { NumberAnimation { duration: UiUtils.theme.calm; easing.type: Easing.OutBack } }
                                    gradient: Gradient {
                                        GradientStop { position: 0; color: shape.on ? "#FB7185" : UiUtils.theme.press }
                                        GradientStop { position: 0.55; color: shape.on ? "#C026D3" : UiUtils.theme.press }
                                        GradientStop { position: 1; color: shape.on ? "#4F46E5" : UiUtils.theme.hover }
                                    }
                                    Sign { anchors.centerIn: parent; line: Qt.alpha("white", shape.on ? 0.95 : 0.4); path: "M7 4.5 L15.5 10 L7 15.5 Z" }
                                }
                            }
                            Words { x: 6; y: 144; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter; text: shape.modelData.name; font.weight: Font.DemiBold }
                            Words { x: 6; y: 164; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter; text: shape.modelData.about; font.pixelSize: 11; color: UiUtils.theme.dim }
                        }
                    }
                }
                Item { width: 1; height: 6 }
                Words { text: KI18n.i18n("Resolution"); color: UiUtils.theme.dim }
                Choice { id: sizes; width: parent.width; model: shapes.model[shapes.current].sizes; current: 2 }
                Item { width: 1; height: 6 }
                Words { text: KI18n.i18n("Frame Rate"); color: UiUtils.theme.dim }
                Choice {
                    id: speeds
                    width: parent.width
                    model: [{ name: "23.98", value: "24000/1001" }, { name: "24", value: "24" }, { name: "25", value: "25" }, { name: "29.97", value: "30000/1001" }, { name: "30", value: "30" }, { name: "50", value: "50" }, { name: "59.94", value: "60000/1001" }, { name: "60", value: "60" }]
                    current: splash.palFps ? 2 : 4
                }
            }

            Row {
                anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
                spacing: 12
                Push {
                    visible: !splash.firstRun
                    text: KI18n.i18n("All Settings…")
                    enabled: splash.actionsEnabled
                    onClicked: splash.openTemplate("")
                }
                Push {
                    strong: true
                    enabled: splash.actionsEnabled
                    text: KI18n.i18n("Start Editing")
                    onClicked: splash.create()
                }
            }
            Words {
                anchors { left: parent.left; bottom: parent.bottom; leftMargin: 28; bottomMargin: 38 }
                readonly property var s: shapes.model[shapes.current].sizes[sizes.current]
                text: s.w + " × " + s.h
                color: UiUtils.theme.dim
            }
        }

        // ---- a word after a crash, or after an update
        Rectangle {
            id: notice
            anchors { left: side.right; right: parent.right; bottom: parent.bottom; margins: 16 }
            height: 56
            radius: 12
            visible: (splash.crashRecovery || splash.wasUpgraded) && splash.working === "" && !splash.sheet
            readonly property color tone: splash.crashRecovery ? UiUtils.theme.danger : UiUtils.theme.accent
            color: Qt.tint(UiUtils.theme.raised, Qt.alpha(tone, 0.16))
            border.color: Qt.alpha(tone, 0.6)
            Words {
                anchors { left: parent.left; right: act.left; margins: 16; verticalCenter: parent.verticalCenter }
                wrapMode: Text.Wrap
                maximumLineCount: 2
                text: splash.crashRecovery ? KI18n.i18n("Favor Cut crashed on last start. Reset config and restart?") : KI18n.i18n("Favor Cut has been updated")
            }
            Push {
                id: act
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                enabled: splash.actionsEnabled
                text: splash.crashRecovery ? KI18n.i18n("Reset") : KI18n.i18n("What's New")
                onClicked: splash.crashRecovery ? splash.resetConfig() : splash.openLink("https://favorcut.pp.ua/")
            }
        }

        // ---- the film is being opened
        Rectangle {
            anchors.fill: parent
            radius: 16
            color: Qt.alpha(UiUtils.theme.window, 0.82)
            opacity: splash.working !== "" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: UiUtils.theme.calm } }
            Column {
                anchors.centerIn: parent
                spacing: 18
                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    source: "qrc:/pics/favor-cut.svg"
                    sourceSize: Qt.size(176, 176)
                    width: 88; height: 88
                }
                Words { anchors.horizontalCenter: parent.horizontalCenter; text: splash.working; font.pixelSize: 15 }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 240; height: 4; radius: 2
                    color: UiUtils.theme.press
                    clip: true
                    Rectangle {
                        id: runner
                        width: 80; height: 4; radius: 2
                        color: UiUtils.theme.accent
                        // Runs in the thread of the renderer: the program itself is busy with the film.
                        XAnimator on x { running: splash.working !== "" && UiUtils.theme.moves; from: -80; to: 240; duration: 1100; loops: Animation.Infinite; easing.type: Easing.InOutQuad }
                    }
                }
            }
        }

        AbstractButton {
            id: shut
            anchors { right: parent.right; top: parent.top; margins: 18 }
            width: 34; height: 34
            hoverEnabled: true
            onClicked: splash.closeApp()
            Accessible.name: KI18n.i18n("Close")
            background: Rectangle { radius: 17; color: shut.hovered ? UiUtils.theme.danger : Qt.alpha(UiUtils.theme.raised, 0.7); Behavior on color { ColorAnimation { duration: UiUtils.theme.fast } } }
            contentItem: Item { Sign { anchors.centerIn: parent; scale: 0.7; line: shut.hovered ? "white" : UiUtils.theme.dim; path: "M4 4 L16 16 M16 4 L4 16" } }
        }

        Rectangle { anchors.fill: parent; radius: 16; color: "transparent"; border.color: UiUtils.theme.borderStrong }
    }
}
