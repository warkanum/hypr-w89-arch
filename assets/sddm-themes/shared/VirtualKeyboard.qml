import QtQuick

// On-screen keyboard docked to the bottom edge; hidden until toggled.
// Loaded dynamically so themes still work without qt6-virtualkeyboard.
Item {
    id: keyboard
    objectName: "virtualKeyboard"
    property bool shown: false
    property Item target: null
    property var panel: null
    readonly property bool available: panel !== null
    // Half the screen width (min 600px); InputPanel height follows its width.
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: Math.min(parent.width, Math.max(600, parent.width * 0.5))
    height: panel ? panel.height : 0
    visible: shown && available
    z: 100

    function toggle() {
        shown = !shown
        if (shown && target) target.forceActiveFocus()
        if (shown) Qt.inputMethod.show()
        else Qt.inputMethod.hide()
    }

    // The keyboard can cover the theme's power row, so keep a hide button beside it.
    Rectangle {
        objectName: "keyboardHide"
        width: 80; height: 32; radius: 4
        x: keyboard.parent ? keyboard.parent.width - keyboard.x - width - 12 : 0
        y: keyboard.height - height - 12
        color: "#ed10151c"
        border.color: "#7d8b9c"
        Text { anchors.centerIn: parent; text: "HIDE ✕"; color: "#e6edf5"; font.pixelSize: 12 }
        MouseArea { anchors.fill: parent; onClicked: keyboard.toggle() }
    }

    Component.onCompleted: {
        try {
            panel = Qt.createQmlObject(
                'import QtQuick.VirtualKeyboard; InputPanel { width: parent.width }', keyboard)
        } catch (error) {
            panel = null
        }
    }
}
