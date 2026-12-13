pragma Singleton

import Quickshell
import QtQuick

// The desktop texts, in the system language.
Singleton {
  readonly property var textsByLanguage: ({
    en: { suspend: "Suspend", lock: "Lock", logout: "Log out", reboot: "Restart", shutdown: "Shut down", appearance: "Appearance", colors: "Colors", fonts: "Fonts", windows: "Windows", cursor: "Cursor", accent: "Theme color", transparency: "Transparency", border: "Border", borderSize: "Thickness", borderColor: "Border color", rounding: "Corners", system: "System", terminal: "Terminal", cursorSize: "Size", wallpaper: "Desktop background", browse: "Browse…", chooseWallpaper: "Choose a desktop background", power: "Lock & sleep", lockAfter: "Lock screen after", suspendAfter: "Suspend after", never: "Never", reset: "Reset", confirmReset: "Confirm", searchApps: "Search apps…", noAppsFound: "No apps found", allApps: "All", development: "Development", internet: "Internet", multimedia: "Multimedia", office: "Office", utilities: "Utilities", favorites: "Favorites", addFavorite: "Add to favorites", removeFavorite: "Remove from favorites", addedToFavorites: "%1 added to favorites", removedFromFavorites: "%1 removed from favorites" },
    es: { suspend: "Suspender", lock: "Bloquear", logout: "Cerrar sesión", reboot: "Reiniciar", shutdown: "Apagar", appearance: "Apariencia", colors: "Colores", fonts: "Fuentes", windows: "Ventanas", cursor: "Cursor", accent: "Color del tema", transparency: "Transparencia", border: "Marco", borderSize: "Grosor", borderColor: "Color del marco", rounding: "Esquinas", system: "Sistema", terminal: "Terminal", cursorSize: "Tamaño", wallpaper: "Fondo de escritorio", browse: "Buscar…", chooseWallpaper: "Elige un fondo de escritorio", power: "Bloqueo y suspensión", lockAfter: "Bloquear la pantalla después de", suspendAfter: "Suspender después de", never: "Nunca", reset: "Restablecer", confirmReset: "Confirmar", searchApps: "Buscar aplicaciones…", noAppsFound: "No se encontraron aplicaciones", allApps: "Todas", development: "Desarrollo", internet: "Internet", multimedia: "Multimedia", office: "Oficina", utilities: "Utilidades", favorites: "Favoritas", addFavorite: "Agregar a favoritas", removeFavorite: "Quitar de favoritas", addedToFavorites: "%1 se agregó a favoritas", removedFromFavorites: "%1 se quitó de favoritas" }
  })

  // es_AR gives es. A language without texts falls back to English
  readonly property string systemLanguage: Qt.locale().name.split("_")[0]
  readonly property var systemTexts: textsByLanguage[systemLanguage] || textsByLanguage.en

  function text(key) {
    return systemTexts[key];
  }
}
