// ignore_for_file: implementation_imports

import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart'
    as bundled_assets;
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:dart_tcod_example/src/tutorial/engine.dart';
import 'package:dart_tcod_example/src/tutorial/entity_factories.dart'
    as entity_factories;
import 'package:dart_tcod_example/src/tutorial/game_map.dart';
import 'package:dart_tcod_example/src/tutorial/procgen.dart';
import 'package:dart_tcod_example/src/tutorial/tile_types.dart' as tile_types;
import 'package:test/test.dart';

void main() {
  group('procgen', () {
    setUpAll(_configureNativeRuntime);
    tearDownAll(internal_runtime.debugResetDefaultTcodRuntimeForTest);

    test(
      'generateDungeonBsp creates a playable map with player and stairs',
      () {
        _requireNativeRuntime();
        final rng = TcodRandom.create(seed: 12345);
        try {
          final engine = _newEngine(rng);
          final dungeon = _generateBspTestDungeon(engine, rng);

          _expectPlayableDungeon(dungeon, engine);
        } finally {
          rng.dispose();
        }
      },
    );

    test('generateDungeonBsp is deterministic for a fixed seed', () {
      _requireNativeRuntime();
      final firstRng = TcodRandom.create(seed: 67890);
      final secondRng = TcodRandom.create(seed: 67890);
      try {
        final first = _generateBspTestDungeon(_newEngine(firstRng), firstRng);
        final second = _generateBspTestDungeon(
          _newEngine(secondRng),
          secondRng,
        );

        expect(_tileSignature(first), equals(_tileSignature(second)));
      } finally {
        firstRng.dispose();
        secondRng.dispose();
      }
    });

    test('GameWorld.generateFloor uses the randomized generator path', () {
      _requireNativeRuntime();
      final rng = TcodRandom.create(seed: 24680);
      try {
        final engine = _newEngine(rng);

        engine.gameWorld.generateFloor();

        _expectPlayableDungeon(engine.gameMap, engine);
      } finally {
        rng.dispose();
      }
    });
  });
}

String? _nativeRuntimeSkipReason;

void _configureNativeRuntime() {
  final libraryPath = _resolveVendoredLibraryPath();
  if (libraryPath == null) {
    _nativeRuntimeSkipReason =
        'No vendored libtcod runtime is available for this host.';
    return;
  }

  final dynamicLibrary = ffi.DynamicLibrary.open(libraryPath);
  final symbolFallbackLibraries = <ffi.DynamicLibrary>[
    if (Platform.isWindows) _openWindowsSdlFallback(libraryPath),
  ];
  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.createTcodLibraryForTest(
      dynamicLibrary,
      symbolFallbackLibraries: symbolFallbackLibraries,
    ),
  );
}

void _requireNativeRuntime() {
  final skipReason = _nativeRuntimeSkipReason;
  if (skipReason != null) {
    markTestSkipped(skipReason);
  }
}

String? _resolveVendoredLibraryPath() {
  final platform = _hostPlatform();
  if (platform == null) {
    return null;
  }
  final vendoredPackage = bundled_assets.vendoredPackageForTarget(
    platform,
    architecture: _hostArchitecture(),
  );
  if (vendoredPackage == null) {
    return null;
  }

  final windows = platform == DesktopPlatform.windows;
  for (final baseDirectory in <Directory>[
    Directory.current,
    Directory.current.parent,
  ]) {
    final path = baseDirectory.uri
        .resolve(vendoredPackage.bundledLibraryPath)
        .toFilePath(windows: windows);
    if (File(path).existsSync()) {
      return path;
    }
  }
  return null;
}

DesktopPlatform? _hostPlatform() {
  if (Platform.isLinux) {
    return DesktopPlatform.linux;
  }
  if (Platform.isMacOS) {
    return DesktopPlatform.macos;
  }
  if (Platform.isWindows) {
    return DesktopPlatform.windows;
  }
  return null;
}

DesktopArchitecture? _hostArchitecture() {
  return switch (ffi.Abi.current()) {
    ffi.Abi.linuxX64 ||
    ffi.Abi.macosX64 ||
    ffi.Abi.windowsX64 => DesktopArchitecture.x64,
    ffi.Abi.linuxArm64 ||
    ffi.Abi.macosArm64 ||
    ffi.Abi.windowsArm64 => DesktopArchitecture.arm64,
    _ => null,
  };
}

ffi.DynamicLibrary _openWindowsSdlFallback(String libraryPath) {
  final sdlLibrary = File.fromUri(
    File(libraryPath).parent.uri.resolve('SDL3.dll'),
  );
  return ffi.DynamicLibrary.open(sdlLibrary.path);
}

const _mapWidth = 50;
const _mapHeight = 35;
const _maxRooms = 12;
const _roomMinSize = 5;
const _roomMaxSize = 9;

Engine _newEngine(TcodRandom rng) {
  final engine = Engine(player: entity_factories.player.copy(), rng: rng);
  engine.gameWorld = GameWorld(
    engine: engine,
    mapWidth: _mapWidth,
    mapHeight: _mapHeight,
    maxRooms: _maxRooms,
    roomMinSize: _roomMinSize,
    roomMaxSize: _roomMaxSize,
    currentFloor: 1,
  );
  return engine;
}

GameMap _generateBspTestDungeon(Engine engine, TcodRandom rng) {
  return generateDungeonBsp(
    maxRooms: _maxRooms,
    roomMinSize: _roomMinSize,
    roomMaxSize: _roomMaxSize,
    mapWidth: _mapWidth,
    mapHeight: _mapHeight,
    engine: engine,
    rng: rng,
  );
}

void _expectPlayableDungeon(GameMap dungeon, Engine engine) {
  expect(dungeon.width, equals(_mapWidth));
  expect(dungeon.height, equals(_mapHeight));
  expect(dungeon.tiles, hasLength(_mapWidth));
  expect(dungeon.tiles.every((column) => column.length == _mapHeight), isTrue);

  expect(dungeon.tiles[engine.player.x][engine.player.y].walkable, isTrue);
  final downstairs = dungeon.downstairsLocation;
  expect(
    dungeon.tiles[downstairs.x][downstairs.y],
    same(tile_types.downStairs),
  );
  expect(_walkableTileCount(dungeon), greaterThan(1));
  expect(
    _canReach(
      dungeon,
      start: (x: engine.player.x, y: engine.player.y),
      end: dungeon.downstairsLocation,
    ),
    isTrue,
  );
}

int _walkableTileCount(GameMap dungeon) {
  var count = 0;
  for (final column in dungeon.tiles) {
    for (final tile in column) {
      if (tile.walkable) {
        count += 1;
      }
    }
  }
  return count;
}

bool _canReach(
  GameMap dungeon, {
  required ({int x, int y}) start,
  required ({int x, int y}) end,
}) {
  final visited = <({int x, int y})>{start};
  final queue = <({int x, int y})>[start];
  var index = 0;

  while (index < queue.length) {
    final point = queue[index++];
    if (point == end) {
      return true;
    }

    for (final next in _neighbors(point)) {
      if (!dungeon.inBounds(next.x, next.y) ||
          visited.contains(next) ||
          !dungeon.tiles[next.x][next.y].walkable) {
        continue;
      }
      visited.add(next);
      queue.add(next);
    }
  }

  return false;
}

Iterable<({int x, int y})> _neighbors(({int x, int y}) point) sync* {
  yield (x: point.x - 1, y: point.y);
  yield (x: point.x + 1, y: point.y);
  yield (x: point.x, y: point.y - 1);
  yield (x: point.x, y: point.y + 1);
}

String _tileSignature(GameMap dungeon) {
  final buffer = StringBuffer();
  for (var y = 0; y < dungeon.height; y++) {
    for (var x = 0; x < dungeon.width; x++) {
      final tile = dungeon.tiles[x][y];
      buffer.write(switch (tile) {
        final value when identical(value, tile_types.downStairs) => '>',
        final value when value.walkable => '.',
        _ => '#',
      });
    }
    buffer.writeln();
  }
  return buffer.toString();
}
