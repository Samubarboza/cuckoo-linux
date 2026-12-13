import Quickshell
import Quickshell.Io
import QtQuick

// The favorite apps of the launcher, saved by their desktop id.
FileView {
  id: root

  path: Quickshell.env("HOME") + "/.config/cuckoo/launcher/favorites.json"
  // The first time there is no file, so the list starts empty
  printErrors: false
  watchChanges: true
  onFileChanged: reload()
  onAdapterUpdated: writeAdapter()

  JsonAdapter {
    id: favorites
    property list<string> appIds: []
  }

  function isFavorite(entry) {
    return favorites.appIds.includes(entry.id);
  }

  function toggleFavorite(entry) {
    if (isFavorite(entry)) favorites.appIds = favorites.appIds.filter(appId => appId !== entry.id);
    else favorites.appIds = favorites.appIds.concat([entry.id]);
  }
}
