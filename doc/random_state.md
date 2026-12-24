# Saving random generator state

A snapshot is an immutable Dart object. You can reuse it after disposing
the original generator. Only the generator needs `dispose()`.

```dart
final state = random.saveState();
random.restoreState(state);

// Save and load with dart:io.
await file.writeAsBytes(state.toBytes());
final loaded = TcodRandomState.fromBytes(await file.readAsBytes());
final resumed = TcodRandom.fromState(loaded);
try {
  print(resumed.nextInt(1, 6));
} finally {
  resumed.dispose();
}
```

Both `fromBytes()` and `toBytes()` copy their data. Changing either byte
array leaves the snapshot intact.

Read `state.seed`, `state.algorithm` and `state.distribution` directly without
creating a generator. The snapshot reports the effective default distribution
as `TcodRandomDistribution.linear`.

Both `TcodRandom.fromState(state)` and `random.restoreState(state)` resume the
sequence at its saved position and restore all three properties. If libtcod
chose the seed, `seed` is null, even when the destination previously had an
explicit seed. Zero is a valid explicit seed.

## Binary format v1

All integers are unsigned and big-endian. There is no alignment padding.

| Offset | Bytes | Field |
| --- | --- | --- |
| 0 | 4 | ASCII `TCRS` |
| 4 | 2 | Version 1 |
| 6 | 1 | Algorithm (0 Mersenne Twister, 1 CMWC) |
| 7 | 1 | Distribution (0 linear, 1 gaussian, 2 gaussianRange, 3 gaussianInverse, 4 gaussianRangeInverse) |
| 8 | 2 | Cursor (0–624 for MT, 0–4095 for CMWC) |
| 10 | 1 | Seed present (0 absent, 1 present) |
| 11 | 4 | Seed (must be zero when absent) |
| 15 | variable | Algorithm payload |

- MT stores 624 consecutive 32-bit words in array order (2511 bytes total).
  Cursor 624 triggers a twist on the next draw.
- CMWC stores the 32-bit carry followed by 4096 consecutive 32-bit words
  in array order (16403 bytes total).

`fromBytes` throws `FormatException` for unknown versions, invalid identifiers,
incorrect lengths, invalid seed encodings, out-of-range cursors, invalid CMWC carry values and a
degenerate MT state. The format has no checksum. Use an outer integrity check
if you need to detect arbitrary changes to the payload.
