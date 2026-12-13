import QtQuick

// A short message at the bottom of the launcher, that goes away by itself.
Rectangle {
  id: root

  width: messageRow.implicitWidth + 32
  height: 36
  radius: height / 2
  color: Theme.background
  border.width: 1
  border.color: Theme.line
  opacity: 0
  visible: opacity > 0

  Behavior on opacity {
    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
  }

  Row {
    id: messageRow
    anchors.centerIn: parent
    spacing: 8

    Text {
      id: iconText
      anchors.verticalCenter: parent.verticalCenter
      color: Theme.accent; font.family: Theme.iconFont; font.pixelSize: 14
    }
    Text {
      id: messageText
      anchors.verticalCenter: parent.verticalCenter
      color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: 13
    }
  }

  Timer {
    id: hideTimer
    interval: 2000
    onTriggered: root.opacity = 0
  }

  function show(message, icon) {
    iconText.text = String.fromCodePoint(icon);
    messageText.text = message;
    opacity = 1;
    hideTimer.restart();
  }

  function hide() {
    hideTimer.stop();
    opacity = 0;
  }
}
