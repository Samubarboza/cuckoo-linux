import Quickshell
import QtQuick

// The lock and sleep section of the theme panel: after how many minutes without use the screen locks
// and the computer suspends. A click saves it at once.
Column {
  id: root

  // Minutes, 0 is never
  readonly property var lockChoices: [5, 10, 15, 30, 0]
  readonly property var suspendChoices: [15, 30, 60, 0]

  spacing: 24

  Column {
    width: parent.width
    spacing: 12

    Text {
      text: Language.text("lockAfter")
      color: Theme.soft; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium
    }

    TimeChoices {
      width: parent.width
      choices: root.lockChoices
      chosenMinutes: Theme.lockAfter
      themeKey: "lock_after"
    }
  }

  Column {
    width: parent.width
    spacing: 12

    Text {
      text: Language.text("suspendAfter")
      color: Theme.soft; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium
    }

    TimeChoices {
      width: parent.width
      choices: root.suspendChoices
      chosenMinutes: Theme.suspendAfter
      themeKey: "suspend_after"
    }
  }

  // One bar split in parts, like the scales in the display popup. The chosen part is filled
  component TimeChoices: Rectangle {
    id: timeBar
    property var choices: []
    property int chosenMinutes: 0
    property string themeKey

    height: 34
    radius: Theme.cornerRadius
    color: "transparent"
    border.width: 1
    border.color: Theme.glass

    Row {
      anchors.fill: parent

      Repeater {
        id: timeParts
        model: timeBar.choices

        Item {
          required property int modelData
          required property int index
          readonly property bool chosen: modelData === timeBar.chosenMinutes
          width: timeBar.width / timeParts.count
          height: timeBar.height

          Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; width: 1; height: parent.height - 12; color: Theme.hover; visible: index > 0 }
          Rectangle { anchors.fill: parent; anchors.margins: 3; radius: Theme.cornerRadius - 3; color: chosen ? Theme.glass : partHover.hovered ? Theme.hover : "transparent" }
          Text {
            anchors.centerIn: parent
            text: modelData === 0 ? Language.text("never") : modelData + " min"
            color: chosen ? Theme.text : Theme.soft
            font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold
          }

          HoverHandler { id: partHover }
          TapHandler { onTapped: if (!chosen) Quickshell.execDetached(["cuckoo-theme", "set", timeBar.themeKey, String(modelData)]) }
        }
      }
    }
  }
}
