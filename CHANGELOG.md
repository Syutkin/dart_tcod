## Unreleased

- **Breaking** Removed `TcodTileset.reserve()` and `notifyTileChanged()`.
  libtcod 2.3.4 keeps both operations internal. Drop preallocation calls and
  write changes with `setTile(codePoint, pixels)`. It grows storage and
  notifies observers automatically. There is no public notification by tile ID.

- **Breaking** `TcodPathfinder.addRoot`, `pathFrom`, and `pathTo` now accept
  an `(x: ..., y: ...)` record. Create a reusable weighted grid with
  `TcodSimpleGraph` and pass it to `TcodPathfinder(graph)`. The frontier comes
  from libtcod, and `resolve(goal: ...)` can stop after settling a single goal.

## 1.0.0

- Initial release.
