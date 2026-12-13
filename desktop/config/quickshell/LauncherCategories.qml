import QtQuick

// The launcher categories, on the left. An app goes in the first category its .desktop file names,
// and an app that names none of them goes in Utilities.
Column {
  id: root

  readonly property var categories: [
    { name: "allApps", icon: 0xf11d9, desktopCategories: [] },
    { name: "favorites", icon: 0xf04d2, desktopCategories: [] },
    { name: "development", icon: 0xf0174, desktopCategories: ["Development"] },
    { name: "internet", icon: 0xf059f, desktopCategories: ["Network"] },
    { name: "multimedia", icon: 0xf040d, desktopCategories: ["AudioVideo", "Audio", "Video", "Graphics", "Game"] },
    { name: "office", icon: 0xf0814, desktopCategories: ["Office", "Education", "Science"] },
    { name: "system", icon: 0xf08bb, desktopCategories: ["System", "Settings"] },
    { name: "utilities", icon: 0xf09ad, desktopCategories: ["Utility"] }
  ]
  property int selectedIndex: 0
  readonly property string selectedCategory: categories[selectedIndex].name

  spacing: 4

  Repeater {
    model: root.categories
    delegate: Rectangle {
      required property var modelData
      required property int index
      readonly property bool highlighted: index === root.selectedIndex
      width: root.width
      height: 40
      radius: Theme.launcherFieldRadius
      color: highlighted || categoryHover.hovered ? Theme.selected : "transparent"
      border.width: 1
      border.color: highlighted ? Theme.accentLine : "transparent"

      Row {
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: String.fromCodePoint(modelData.icon)
          color: highlighted ? Theme.accent : Theme.soft
          font.family: Theme.iconFont; font.pixelSize: 16
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: Language.text(modelData.name)
          color: highlighted ? Theme.accent : Theme.soft
          font.family: Theme.fontFamily; font.pixelSize: 14
          font.weight: highlighted ? Font.DemiBold : Font.Medium
        }
      }

      HoverHandler { id: categoryHover }
      TapHandler { onTapped: root.selectedIndex = index }
    }
  }

  function selectPreviousCategory() {
    selectedIndex = (selectedIndex + categories.length - 1) % categories.length;
  }

  function selectNextCategory() {
    selectedIndex = (selectedIndex + 1) % categories.length;
  }

  function categoryOf(entry) {
    var matchingCategory = categories.find(category => category.desktopCategories.some(name => entry.categories.includes(name)));
    return matchingCategory ? matchingCategory.name : "utilities";
  }
}
