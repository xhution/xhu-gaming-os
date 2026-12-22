// xhu gaming OS – startbild efter inloggning (ersätter Bazzites)
import QtQuick

Rectangle {
    id: root
    color: "#070707"
    property int stage

    onStageChanged: {
        if (stage == 2) {
            introAnimation.running = true
        }
    }

    Item {
        anchors.centerIn: parent
        width: 220
        height: 260

        Image {
            id: logo
            anchors.horizontalCenter: parent.horizontalCenter
            source: "images/logo.png"
            width: 180
            height: 180
            sourceSize.width: 360
            sourceSize.height: 360
            smooth: true
            opacity: 0
        }

        Rectangle {
            id: track
            anchors.top: logo.bottom
            anchors.topMargin: 36
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200
            height: 4
            radius: 2
            color: "#1e1e1e"

            Rectangle {
                height: parent.height
                radius: 2
                color: "#BFFF00"
                width: parent.width * Math.min(1, root.stage / 6)
                Behavior on width { NumberAnimation { duration: 300 } }
            }
        }
    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: logo
        from: 0
        to: 1
        duration: 400
        easing.type: Easing.InOutQuad
    }

    Component.onCompleted: logo.opacity = 1
}
