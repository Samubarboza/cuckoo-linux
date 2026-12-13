import QtQuick

// The menu of an app in the launcher, on a right click. It adds or removes the app from the favorites.
Rectangle {
  id: root

  property var entry: null
  property bool isFavorite: false
  readonly property bool isOpen: entry !== null

  signal favoriteToggled

  width: optionRow.implicitWidth + 36
  height: 48
  visible: isOpen
  radius: Theme.launcherFieldRadius
  color: Theme.background
  border.width: 1
  border.color: Theme.line

  Rectangle {
    anchors.fill: parent
    anchors.margins: 4
    radius: Theme.launcherFieldRadius - 4
    color: optionHover.hovered ? Theme.selected : "transparent"

    Row {
      id: optionRow
      anchors.left: parent.left
      anchors.leftMargin: 14
      anchors.verticalCenter: parent.verticalCenter
      spacing: 12

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: String.fromCodePoint(root.isFavorite ? 0xf04ce : 0xf04d2)
        color: Theme.soft; font.family: Theme.iconFont; font.pixelSize: 16
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Language.text(root.isFavorite ? "removeFavorite" : "addFavorite")
        color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: 14
      }
    }

    HoverHandler { id: optionHover }
    // A MouseArea keeps the click, so the app under the menu does not open
    MouseArea {
      anchors.fill: parent
      onClicked: root.favoriteToggled()
    }
  }

  function openAt(appEntry, isAppFavorite, menuX, menuY) {
    entry = appEntry;
    isFavorite = isAppFavorite;
    x = menuX;
    y = menuY;
  }

  function close() {
    entry = null;
  }
}
