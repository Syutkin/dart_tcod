## Unreleased

- **Breaking** Removed `TcodTileset.reserve()` and `notifyTileChanged()`.
  libtcod 2.3.4 keeps both operations internal. Drop preallocation calls and
  write changes with `setTile(codePoint, pixels)`. It grows storage and
  notifies observers automatically. There is no public notification by tile ID.

## 1.0.0

- Initial release.
