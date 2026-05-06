import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/console/src/tcod_console.dart'
    as console_internal;
import 'package:dart_tcod/src/context/src/tcod_context.dart'
    as context_internal;
import 'package:dart_tcod/src/image/src/tcod_image.dart' as image_internal;
import 'package:dart_tcod/src/map/src/tcod_map.dart' as map_internal;
import 'package:dart_tcod/src/path/src/tcod_path.dart' as path_internal;
import 'package:dart_tcod/src/path/src/tcod_pathfinder.dart'
    as pathfinder_internal;
import 'package:dart_tcod/src/random/src/tcod_random.dart' as random_internal;
import 'package:dart_tcod/src/tileset/src/tcod_tileset.dart'
    as tileset_internal;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:test/test.dart';

void main() {
  group('OwnedNativeResource', () {
    late FakeNativeResourceFinalizerRegistry finalizerRegistry;

    setUp(() {
      finalizerRegistry = FakeNativeResourceFinalizerRegistry();
      debugSetNativeResourceFinalizerRegistryForTest(finalizerRegistry);
    });

    tearDown(debugResetNativeResourceFinalizerRegistryForTest);

    test('guarded use succeeds before disposal', () {
      final resource = FakeOwnedNativeResource();

      expect(resource.touch(), 'ok');
      expect(resource.cleanupCalls, 0);
    });

    test('first dispose releases the resource exactly once', () {
      final resource = FakeOwnedNativeResource();

      resource.dispose();

      expect(resource.cleanupCalls, 1);
    });

    test('second dispose is a no-op', () {
      final resource = FakeOwnedNativeResource();

      resource.dispose();
      resource.dispose();

      expect(resource.cleanupCalls, 1);
    });

    test('guarded use after disposal throws TcodDisposedException', () {
      final resource = FakeOwnedNativeResource();
      resource.dispose();

      expect(
        () => resource.touch(),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'FakeOwnedNativeResource',
              )
              .having((error) => error.operation, 'operation', 'touch'),
        ),
      );
    });

    test('failed cleanup still leaves the resource disposed', () {
      final resource = ThrowingOwnedNativeResource();

      expect(resource.touch(), 'ok');
      expect(resource.cleanupCalls, 0);

      expect(resource.dispose, throwsStateError);
      expect(resource.cleanupCalls, 1);
      expect(resource.dispose, returnsNormally);
      expect(resource.cleanupCalls, 1);
      expect(() => resource.touch(), throwsA(isA<TcodDisposedException>()));
    });

    test('exception text includes the resource type and operation name', () {
      final resource = FakeOwnedNativeResource();
      resource.dispose();

      expect(
        () => resource.touch(),
        throwsA(
          isA<TcodDisposedException>().having(
            (error) => error.toString(),
            'toString',
            allOf(contains('FakeOwnedNativeResource'), contains('touch')),
          ),
        ),
      );
    });

    test('registering a finalizer attaches one token', () {
      final resource = FakeOwnedNativeResource();
      final pointer = ffi.Pointer<ffi.Int>.fromAddress(0x101);

      resource.registerFinalizer(pointer);

      expect(finalizerRegistry.attached, hasLength(1));
      expect(finalizerRegistry.attached.single.resource, same(resource));
      expect(finalizerRegistry.attached.single.token.pointer.address, 0x101);
      expect(finalizerRegistry.detached, isEmpty);
    });

    test('explicit dispose detaches before cleanup and cleans up once', () {
      final resource = FakeOwnedNativeResource();
      final pointer = ffi.Pointer<ffi.Int>.fromAddress(0x102);
      resource.registerFinalizer(pointer);

      resource.dispose();
      resource.dispose();

      expect(finalizerRegistry.detached, [
        finalizerRegistry.attached.single.token,
      ]);
      expect(resource.cleanupCalls, 1);
      expect(resource.releaseCalls, 0);
    });

    test('fake finalizer release invokes the native release callback once', () {
      final resource = FakeOwnedNativeResource();
      final pointer = ffi.Pointer<ffi.Int>.fromAddress(0x103);
      resource.registerFinalizer(pointer);

      finalizerRegistry.releaseAttached(0);
      finalizerRegistry.releaseAttached(0);

      expect(resource.releaseCalls, 1);
      expect(resource.releasedPointers, [0x103]);
      expect(resource.touch(), 'ok');
    });

    test('re-registering a finalizer detaches the previous token', () {
      final resource = FakeOwnedNativeResource();
      resource.registerFinalizer(ffi.Pointer<ffi.Int>.fromAddress(0x104));
      final firstToken = finalizerRegistry.attached.single.token;

      resource.registerFinalizer(ffi.Pointer<ffi.Int>.fromAddress(0x105));

      expect(finalizerRegistry.detached, [firstToken]);
      expect(finalizerRegistry.attached, hasLength(2));
      expect(finalizerRegistry.attached.last.token.pointer.address, 0x105);
    });

    test('current wrapper create paths register native finalizers', () {
      final console = console_internal.createTcodConsoleForTest(
        width: 2,
        height: 2,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x201),
        deleteNativeConsole: (_) {},
      );
      final context = context_internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 2, rows: 2),
        createNativeContext:
            ({
              required int columns,
              required int rows,
              required bindings.TCOD_renderer_t rendererType,
              required bool vsync,
              required int sdlWindowFlags,
              required String windowTitle,
              required List<String> argv,
              required int windowX,
              required int windowY,
              required bool windowXyDefined,
              required int pixelWidth,
              required int pixelHeight,
              required ffi.Pointer<bindings.TCOD_Console>? console,
              required ffi.Pointer<bindings.TCOD_Tileset>? tileset,
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x202),
        deleteNativeContext: (_) {},
      );
      final tileset = tileset_internal.loadTcodTilesetForTest(
        path: 'tiles.png',
        columns: 1,
        rows: 1,
        charmap: const <int>[0],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x203),
        deleteNativeTileset: (_) {},
      );
      final map = map_internal.createTcodMapForTest(
        width: 2,
        height: 2,
        createNativeMap: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Map>.fromAddress(0x204),
        deleteNativeMap: (_) {},
      );
      final random = random_internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0x205),
        deleteNativeRandom: (_) {},
      );
      final path = path_internal.createTcodPathForTest(
        map: map,
        createNativePath: (nativeMap, {required diagonalCost}) =>
            ffi.Pointer<bindings.TCOD_Path>.fromAddress(0x206),
        deleteNativePath: (_) {},
      );
      final pathfinder = pathfinder_internal.createTcodPathfinderForTest(
        width: 1,
        height: 1,
        costs: const <int>[1],
        createNativePathfinder: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(0x207),
        deleteNativePathfinder: (_) {},
      );
      final image = image_internal.createTcodImageForTest(
        width: 1,
        height: 1,
        createNativeImage: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Image>.fromAddress(0x208),
        deleteNativeImage: (_) {},
      );

      addTearDown(console.dispose);
      addTearDown(context.dispose);
      addTearDown(tileset.dispose);
      addTearDown(map.dispose);
      addTearDown(random.dispose);
      addTearDown(path.dispose);
      addTearDown(pathfinder.dispose);
      addTearDown(image.dispose);

      expect(
        finalizerRegistry.attached.map((entry) => entry.token.pointer.address),
        containsAll(<int>[
          0x201,
          0x202,
          0x203,
          0x204,
          0x205,
          0x206,
          0x207,
          0x208,
        ]),
      );
    });
  });
}

final class FakeOwnedNativeResource extends OwnedNativeResource {
  int cleanupCalls = 0;
  int releaseCalls = 0;
  final List<int> releasedPointers = <int>[];

  String touch() {
    ensureNotDisposed('touch');
    return 'ok';
  }

  void registerFinalizer(ffi.Pointer<ffi.Int> pointer) {
    registerNativeFinalizer(pointer, (nativePointer) {
      releaseCalls++;
      releasedPointers.add(nativePointer.address);
    });
  }

  @override
  void disposeResource() {
    cleanupCalls++;
  }
}

final class ThrowingOwnedNativeResource extends OwnedNativeResource {
  int cleanupCalls = 0;

  String touch() {
    ensureNotDisposed('touch');
    return 'ok';
  }

  @override
  void disposeResource() {
    cleanupCalls++;
    throw StateError('cleanup failed');
  }
}

final class FakeNativeResourceFinalizerRegistry
    implements NativeResourceFinalizerRegistry {
  final attached =
      <
        ({
          OwnedNativeResource resource,
          NativeResourceFinalizerToken<ffi.NativeType> token,
        })
      >[];
  final detached = <NativeResourceFinalizerToken<ffi.NativeType>>[];

  @override
  void attach(
    OwnedNativeResource resource,
    NativeResourceFinalizerToken<ffi.NativeType> token,
  ) {
    attached.add((resource: resource, token: token));
  }

  @override
  void detach(NativeResourceFinalizerToken<ffi.NativeType> token) {
    detached.add(token);
  }

  void releaseAttached(int index) {
    attached[index].token.release();
  }
}
