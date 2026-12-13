pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// One source of truth for the bar look: sizes, fonts and colors.
// The accent, the fonts, the opacity, the border, the corners and the cursor come from the theme, so they change live with cuckoo-theme.
Singleton {
  // The theme made by cuckoo-theme. Until that file exists, the default theme of the package.
  FileView {
    path: Quickshell.env("HOME") + "/.config/cuckoo/theme/theme.json"
    blockLoading: true
    watchChanges: true
    onFileChanged: reload()
    JsonAdapter {
      id: chosenTheme
      property string accent
      property string font
      property string font_style
      property string terminal_font
      property string terminal_font_style
      property real window_opacity
      // -1 until the file is read, because 0 is a real value: no border, square corners
      property int border_size: -1
      property string border_color
      property int rounding: -1
      property string cursor
      property int cursor_size
      property string wallpaper
      // -1 until the file is read, because 0 is a real value: never
      property int lock_after: -1
      property int suspend_after: -1
    }
  }
  FileView {
    path: "/usr/share/cuckoo/theme.json"
    blockLoading: true
    JsonAdapter {
      id: defaultTheme
      property string accent
      property string font
      property string font_style
      property string terminal_font
      property string terminal_font_style
      property real window_opacity
      property int border_size
      property string border_color
      property int rounding
      property string cursor
      property int cursor_size
      property string wallpaper
      property int lock_after
      property int suspend_after
    }
  }

  // Sizes
  readonly property int barHeight: 30
  readonly property int cornerRadius: 7

  // Fonts
  readonly property string fontFamily: chosenTheme.font || defaultTheme.font
  // The bar only takes the family. The style and the terminal font are for the theme panel
  readonly property string fontStyle: chosenTheme.font_style || defaultTheme.font_style
  readonly property string terminalFont: chosenTheme.terminal_font || defaultTheme.terminal_font
  readonly property string terminalFontStyle: chosenTheme.terminal_font_style || defaultTheme.terminal_font_style
  readonly property string iconFont: "JetBrainsMono Nerd Font Propo"
  readonly property int fontSize: 13
  readonly property int fontWeight: Font.Medium

  // Text, from strong to soft
  readonly property color text: "#ffffff"
  readonly property color soft: Qt.rgba(1, 1, 1, 0.85)
  readonly property color dim: Qt.rgba(1, 1, 1, 0.50)

  // White layers on the dark cards, from light to strong
  readonly property color selected: Qt.rgba(1, 1, 1, 0.10)
  readonly property color line: Qt.rgba(1, 1, 1, 0.12)
  readonly property color hover: Qt.rgba(1, 1, 1, 0.14)
  readonly property color glass: Qt.rgba(1, 1, 1, 0.22)

  // Accent and alerts: soft colors from one family. The soft and line versions follow their color
  readonly property color accent: chosenTheme.accent || defaultTheme.accent
  readonly property color accentSoft: Qt.rgba(accent.r, accent.g, accent.b, 0.12)
  readonly property color accentLine: Qt.rgba(accent.r, accent.g, accent.b, 0.22)
  readonly property color red: "#f38ba8"
  readonly property color redSoft: Qt.rgba(red.r, red.g, red.b, 0.12)
  readonly property color redLine: Qt.rgba(red.r, red.g, red.b, 0.22)
  readonly property color amber: "#f9e2af"
  // The colors to pick in the theme panel, from Catppuccin Mocha. Red and yellow are left out, they are the alerts
  readonly property var paletteColors: ["#89b4fa", "#74c7ec", "#94e2d5", "#a6e3a1", "#fab387", "#f5c2e7", "#cba6f7", "#b4befe"]

  // Bar background, dark glass from top to bottom
  readonly property color barTop: Qt.rgba(0, 0, 0, 0.28)
  readonly property color barBottom: Qt.rgba(0, 0, 0, 0.10)

  // One dark background for every card: popups, launcher and power menu
  readonly property color background: "#161a1f"
  // The same opacity as the windows, from the theme
  readonly property real windowOpacity: chosenTheme.window_opacity || defaultTheme.window_opacity
  readonly property color card: Qt.rgba(background.r, background.g, background.b, windowOpacity)
  // The bar popups start transparent on top, so they come out of the bar
  readonly property color cardTransparent: Qt.rgba(background.r, background.g, background.b, 0)
  readonly property int cardRadius: 14

  // Window border and corners, from the theme. Hyprland draws them, the theme panel shows them
  readonly property int borderSize: chosenTheme.border_size >= 0 ? chosenTheme.border_size : defaultTheme.border_size
  readonly property int defaultBorderSize: defaultTheme.border_size
  readonly property color borderColor: chosenTheme.border_color || defaultTheme.border_color
  readonly property int windowRounding: chosenTheme.rounding >= 0 ? chosenTheme.rounding : defaultTheme.rounding

  // Mouse cursor, from the theme. Hyprland draws it, the theme panel shows it
  readonly property string cursorTheme: chosenTheme.cursor || defaultTheme.cursor
  readonly property int cursorSize: chosenTheme.cursor_size || defaultTheme.cursor_size

  // Wallpaper, from the theme. swaybg draws it, the theme panel shows it
  readonly property string wallpaper: chosenTheme.wallpaper || defaultTheme.wallpaper

  // Minutes without use before the lock and the suspend, from the theme. 0 is never. hypridle uses them
  readonly property int lockAfter: chosenTheme.lock_after >= 0 ? chosenTheme.lock_after : defaultTheme.lock_after
  readonly property int suspendAfter: chosenTheme.suspend_after >= 0 ? chosenTheme.suspend_after : defaultTheme.suspend_after

  // App launcher
  readonly property int launcherRadius: 18
  readonly property int launcherFieldRadius: 12
  readonly property int launcherCellRadius: 14

  // Theme panel, the same shape as the launcher
  readonly property int themePanelRadius: launcherRadius
  readonly property int themePanelSectionRadius: launcherFieldRadius

  // Power menu
  readonly property int powerMenuRadius: 20
  readonly property int powerButtonRadius: 15
  readonly property int powerIconRadius: 10
}
