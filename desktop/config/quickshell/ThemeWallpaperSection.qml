import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick

// The desktop background section of the theme panel: the system wallpapers and the pictures of the user,
// and a button to look for a picture in any folder. A click, or Enter, saves it and shows it at once.
Column {
  id: root

  // The panel is open and this section is the chosen one
  property bool active: false
  // The list comes from cuckoo-theme, so it only has what cuckoo-theme set accepts
  property var wallpapers: []
  readonly property int columnCount: 3
  readonly property int thumbnailGap: 8
  readonly property Item focusItem: wallpaperGrid

  signal browsing()

  spacing: 12

  // Asked again each time, so a new picture shows up without a restart
  onActiveChanged: if (active) wallpaperFiles.running = true

  Process {
    id: wallpaperFiles
    command: ["cuckoo-theme", "wallpapers"]
    stdout: StdioCollector { id: wallpaperOutput; onStreamFinished: root.wallpapers = root.parseWallpapers(wallpaperOutput.text) }
  }

  // Cancel gives no path, so nothing is saved. cuckoo-theme checks the picture before it saves it
  Process {
    id: fileWindow
    command: ["zenity", "--file-selection", "--title=" + Language.text("chooseWallpaper"),
      "--filename=" + Quickshell.env("HOME") + "/",
      "--file-filter=Images | *.png *.jpg *.jpeg *.webp *.PNG *.JPG *.JPEG *.WEBP"]
    stdout: StdioCollector { id: fileWindowOutput; onStreamFinished: root.saveWallpaper(fileWindowOutput.text.trim()) }
  }

  GridView {
    id: wallpaperGrid
    width: parent.width
    height: 262
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    cellWidth: width / root.columnCount
    cellHeight: Math.round(cellWidth * 10 / 16)
    model: root.wallpapers
    Keys.onReturnPressed: root.saveWallpaper(root.wallpapers[currentIndex])
    Keys.onEnterPressed: root.saveWallpaper(root.wallpapers[currentIndex])

    delegate: Item {
      required property string modelData
      required property int index
      readonly property bool chosen: modelData === Theme.wallpaper
      readonly property bool highlighted: index === wallpaperGrid.currentIndex && wallpaperGrid.activeFocus
      width: wallpaperGrid.cellWidth
      height: wallpaperGrid.cellHeight

      ClippingRectangle {
        anchors.fill: parent
        anchors.margins: root.thumbnailGap / 2
        radius: Theme.cornerRadius
        color: Theme.selected

        Image {
          anchors.fill: parent
          source: root.fileUrl(modelData)
          sourceSize: Qt.size(320, 200)
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
        }
      }

      // The chosen wallpaper has the accent edge, the one under the mouse or the keys a soft edge
      Rectangle {
        anchors.fill: parent
        anchors.margins: root.thumbnailGap / 2
        radius: Theme.cornerRadius
        color: "transparent"
        border.width: chosen ? 2 : highlighted || thumbnailHover.hovered ? 1 : 0
        border.color: chosen ? Theme.accent : Theme.glass
      }

      HoverHandler { id: thumbnailHover }
      TapHandler {
        onTapped: {
          wallpaperGrid.currentIndex = index;
          root.saveWallpaper(modelData);
        }
      }
    }
  }

  Rectangle {
    width: browseText.implicitWidth + 28
    height: 34
    radius: Theme.themePanelSectionRadius
    color: browseHover.hovered ? Theme.hover : Theme.selected
    border.width: 1
    border.color: Theme.line

    Text {
      id: browseText
      anchors.centerIn: parent
      text: Language.text("browse")
      color: Theme.soft; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium
    }

    HoverHandler { id: browseHover }
    TapHandler { onTapped: root.browse() }
  }

  // Output that is not json gives an empty list, so a broken cuckoo-theme never breaks the panel
  function parseWallpapers(output) {
    try {
      var wallpaperList = JSON.parse(output);
      return Array.isArray(wallpaperList) ? wallpaperList : [];
    } catch (error) {
      return [];
    }
  }

  // Each part of the path is encoded, so a name with spaces or # still loads
  function fileUrl(filePath) {
    return "file://" + filePath.split("/").map(encodeURIComponent).join("/");
  }

  function browse() {
    if (fileWindow.running) return;
    root.browsing();
    fileWindow.running = true;
  }

  function saveWallpaper(wallpaperFile) {
    if (!wallpaperFile || wallpaperFile === Theme.wallpaper) return;
    Quickshell.execDetached(["cuckoo-theme", "set", "wallpaper", wallpaperFile]);
  }
}
