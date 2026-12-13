import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick

// App launcher: a search box, the categories and a grid of the installed apps, in the middle of the screen.
PanelWindow {
  id: root

  readonly property int columns: 6
  readonly property int rows: 5
  readonly property int iconSize: 56
  readonly property int categoryListWidth: 180
  property bool shown: false
  property string query: ""
  // The keyboard stays in the search box, the arrows move the categories or the grid
  property bool isCategoryListFocused: false
  property point lastMousePosition: Qt.point(-1, -1)
  readonly property var installedApps: DesktopEntries.applications.values
    .filter(entry => !entry.noDisplay)
    .sort((a, b) => a.name.localeCompare(b.name))
  readonly property var foundApps: installedApps.filter(entry => isInSelectedCategory(entry) && entry.name.toLowerCase().includes(query.toLowerCase()))

  implicitWidth: screen ? Math.round(screen.width * 0.7) : 900
  implicitHeight: content.implicitHeight + 48
  color: "transparent"
  visible: shown || fade.running
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "cuckoo-launcher"
  WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  // Hyprland sends super+D here (quickshell:launcher in hyprland.lua)
  GlobalShortcut {
    name: "launcher"
    description: "Open or close the app launcher"
    onPressed: root.toggle()
  }

  // Clicking outside the card closes it
  HyprlandFocusGrab {
    windows: [root]
    active: root.shown
    onCleared: root.close()
  }

  LauncherFavorites { id: favoriteApps }

  Rectangle {
    id: card
    anchors.fill: parent
    radius: Theme.launcherRadius
    color: Theme.card
    border.width: 1
    border.color: Theme.line
    opacity: root.shown ? 1 : 0

    Behavior on opacity {
      NumberAnimation { id: fade; duration: 220; easing.type: Easing.OutCubic }
    }

    Column {
      id: content
      anchors.fill: parent
      anchors.margins: 24
      spacing: 20

      Rectangle {
        width: parent.width
        height: 40
        radius: Theme.launcherFieldRadius
        color: Theme.hover

        Row {
          anchors.fill: parent
          anchors.leftMargin: 16; anchors.rightMargin: 16
          spacing: 8
          Text {
            id: searchIcon
            anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(0xf0349)
            color: Theme.text; font.family: Theme.iconFont; font.pixelSize: 16
          }
          TextInput {
            id: search
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - searchIcon.width - parent.spacing
            color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: 14
            clip: true
            // The search looks in all the apps
            onTextChanged: {
              root.query = text;
              root.isCategoryListFocused = false;
              if (text) categoryList.selectedIndex = 0;
              grid.currentIndex = 0;
            }
            Keys.onPressed: function (event) { root.handleKey(event); }

            Text {
              visible: !search.text
              text: Language.text("searchApps")
              color: Theme.dim; font: search.font
            }
          }
        }
      }

      Row {
        width: parent.width
        height: grid.cellHeight * root.rows
        spacing: 16

        LauncherCategories {
          id: categoryList
          width: root.categoryListWidth
          onSelectedIndexChanged: root.showFirstApp()
        }

        Rectangle {
          width: 1
          height: parent.height
          color: Theme.line
        }

        Item {
          width: parent.width - categoryList.width - 1 - parent.spacing * 2
          height: parent.height

          HoverHandler { onPointChanged: root.selectAppUnderMouse(point.position) }

          GridView {
            id: grid
            anchors.fill: parent
            cellWidth: width / root.columns
            cellHeight: root.iconSize + 54
            model: root.foundApps
            keyNavigationWraps: true
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            delegate: Item {
              required property var modelData
              required property int index
              readonly property bool selected: index === grid.currentIndex && !root.isCategoryListFocused
              width: grid.cellWidth
              height: grid.cellHeight

              Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                radius: Theme.launcherCellRadius
                color: selected ? Theme.hover : "transparent"
                border.width: selected ? 1 : 0
                border.color: Theme.line

                Column {
                  anchors.centerIn: parent
                  width: parent.width - 12
                  spacing: 8
                  IconImage {
                    anchors.horizontalCenter: parent.horizontalCenter
                    implicitSize: root.iconSize
                    source: root.iconFor(modelData)
                  }
                  Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: modelData.name
                    color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: 12
                  }
                }
              }

              TapHandler { onTapped: root.launch(index) }
              TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: eventPoint => root.openAppMenu(index, parent.mapToItem(card, eventPoint.position.x, eventPoint.position.y))
              }
            }
          }

          Text {
            anchors.centerIn: parent
            visible: root.foundApps.length === 0
            text: Language.text("noAppsFound")
            color: Theme.dim; font.family: Theme.fontFamily; font.pixelSize: 14
          }
        }
      }
    }

    // A click outside the open menu only closes it
    MouseArea {
      anchors.fill: parent
      enabled: appMenu.isOpen
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      onPressed: appMenu.close()
    }

    LauncherAppMenu {
      id: appMenu
      onFavoriteToggled: {
        root.toggleFavorite(entry);
        close();
      }
    }

    LauncherToast {
      id: toast
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 16
    }
  }

  function handleKey(event) {
    if (event.key === Qt.Key_Escape && appMenu.isOpen) appMenu.close();
    else if (event.key === Qt.Key_Escape) close();
    else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) isCategoryListFocused = !isCategoryListFocused;
    else if (isCategoryListFocused) return handleCategoryListKey(event);
    else return handleGridKey(event);
    event.accepted = true;
  }

  // Up and down change the category. Right or Enter go to the grid
  function handleCategoryListKey(event) {
    if (event.key === Qt.Key_Up) categoryList.selectPreviousCategory();
    else if (event.key === Qt.Key_Down) categoryList.selectNextCategory();
    else if (event.key === Qt.Key_Right || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) isCategoryListFocused = false;
    else if (event.key !== Qt.Key_Left) return;
    event.accepted = true;
  }

  // Left on the first column goes to the categories
  function handleGridKey(event) {
    var isOnFirstColumn = grid.count === 0 || grid.currentIndex % columns === 0;
    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) launch(grid.currentIndex);
    else if (event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) toggleFavoriteAt(grid.currentIndex);
    else if (event.key === Qt.Key_Left && isOnFirstColumn) isCategoryListFocused = true;
    else if (event.key === Qt.Key_Left) grid.moveCurrentIndexLeft();
    else if (event.key === Qt.Key_Right) grid.moveCurrentIndexRight();
    else if (event.key === Qt.Key_Up) grid.moveCurrentIndexUp();
    else if (event.key === Qt.Key_Down) grid.moveCurrentIndexDown();
    else return;
    event.accepted = true;
  }

  // Some apps give a full file path as their icon instead of a theme name
  function iconFor(entry) {
    if (entry.icon.startsWith("/")) return "file://" + entry.icon;
    return Quickshell.iconPath(entry.icon, "application-x-executable");
  }

  function isInSelectedCategory(entry) {
    var selectedCategory = categoryList.selectedCategory;
    if (selectedCategory === "allApps") return true;
    if (selectedCategory === "favorites") return favoriteApps.isFavorite(entry);
    return categoryList.categoryOf(entry) === selectedCategory;
  }

  function toggleFavoriteAt(appIndex) {
    if (appIndex < 0 || appIndex >= foundApps.length) return;
    toggleFavorite(foundApps[appIndex]);
  }

  function toggleFavorite(entry) {
    favoriteApps.toggleFavorite(entry);
    if (favoriteApps.isFavorite(entry)) toast.show(Language.text("addedToFavorites").arg(entry.name), 0xf04ce);
    else toast.show(Language.text("removedFromFavorites").arg(entry.name), 0xf04d2);
  }

  // The menu opens at the mouse, always inside the card
  function openAppMenu(appIndex, mousePosition) {
    var entry = foundApps[appIndex];
    var menuX = Math.min(mousePosition.x, card.width - appMenu.width - 8);
    var menuY = Math.min(mousePosition.y, card.height - appMenu.height - 8);
    appMenu.openAt(entry, favoriteApps.isFavorite(entry), menuX, menuY);
  }

  // When the apps change under a still mouse, Qt reports a hover too. Only a real move selects
  function selectAppUnderMouse(mousePosition) {
    if (mousePosition.x === lastMousePosition.x && mousePosition.y === lastMousePosition.y) return;
    lastMousePosition = mousePosition;
    var appIndex = grid.indexAt(mousePosition.x + grid.contentX, mousePosition.y + grid.contentY);
    if (appIndex < 0) return;
    grid.currentIndex = appIndex;
    isCategoryListFocused = false;
  }

  function showFirstApp() {
    grid.currentIndex = 0;
    grid.positionViewAtBeginning();
  }

  function launch(appIndex) {
    if (appIndex < 0 || appIndex >= foundApps.length) return;
    foundApps[appIndex].execute();
    close();
  }

  // Open on the screen that has the focus, with an empty search and all the apps
  function open() {
    var focusedName = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
    screen = Quickshell.screens.find(s => s.name === focusedName) || Quickshell.screens[0];
    search.text = "";
    categoryList.selectedIndex = 0;
    isCategoryListFocused = false;
    showFirstApp();
    shown = true;
    search.forceActiveFocus();
  }
  function close() {
    shown = false;
    appMenu.close();
    toast.hide();
  }
  function toggle() {
    if (shown) close();
    else open();
  }
}
