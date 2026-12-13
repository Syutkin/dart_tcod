import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'native map FOV smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('computeFov returns an independent mask indexed by x and y', () {
        _configureNativeRuntime();
        const transparency = [
          [true, true, true],
          [true, true, true],
          [true, false, true],
          [true, true, true],
          [true, true, true],
        ];
        const origin = (x: 0, y: 1);
        const algorithm = TcodFovAlgorithm.symmetricShadowcast;

        final visible = computeFov(transparency, origin, algorithm: algorithm);
        expect(visible, hasLength(5));
        expect(visible.map((column) => column.length), everyElement(3));
        expect(visible[0][1], isTrue);
        expect(visible[2][1], isTrue);
        expect(visible[3][1], isFalse);

        final darkWalls = computeFov(
          transparency,
          origin,
          lightWalls: false,
          algorithm: algorithm,
        );
        expect(darkWalls[2][1], isFalse);

        final near = computeFov(
          transparency,
          origin,
          maxRadius: 2,
          algorithm: algorithm,
        );
        expect(near[1][1], isTrue);
        expect(near[2][1], isFalse);
        expect(visible[2][1], isTrue);
        expect(transparency[2][1], isFalse);
      });

      test('open map FOV reaches every cell with unlimited radius', () {
        _configureNativeRuntime();

        final map = TcodMap.create(width: 5, height: 5);
        addTearDown(map.dispose);

        map.clear(transparent: true, walkable: true);
        map.computeFov(2, 2, algorithm: TcodFovAlgorithm.symmetricShadowcast);

        expect(_visibilityGrid(map), <String>[
          '#####',
          '#####',
          '#####',
          '#####',
          '#####',
        ]);
      });

      test('opaque wall blocks cells behind it on the same row', () {
        _configureNativeRuntime();

        final map = TcodMap.create(width: 5, height: 3);
        addTearDown(map.dispose);

        map.clear(transparent: true, walkable: true);
        map.setProperties(2, 1, transparent: false, walkable: false);
        map.computeFov(
          0,
          1,
          lightWalls: true,
          algorithm: TcodFovAlgorithm.symmetricShadowcast,
        );

        expect(map.isInFov(0, 1), isTrue);
        expect(map.isInFov(1, 1), isTrue);
        expect(map.isInFov(2, 1), isTrue);
        expect(map.isInFov(3, 1), isFalse);

        map.computeFov(
          0,
          1,
          lightWalls: false,
          algorithm: TcodFovAlgorithm.symmetricShadowcast,
        );

        expect(map.isInFov(0, 1), isTrue);
        expect(map.isInFov(1, 1), isTrue);
        expect(map.isInFov(2, 1), isFalse);
        expect(map.isInFov(3, 1), isFalse);
      });
    },
  );
}

void _configureNativeRuntime() {
  final environment = resolveSmokeEnvironment();
  final dynamicLibrary = ffi.DynamicLibrary.open(
    environment.host.packagedLibraryPath,
  );

  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.createTcodLibraryForTest(dynamicLibrary),
  );
}

List<String> _visibilityGrid(TcodMap map) {
  return List<String>.generate(map.height, (y) {
    return String.fromCharCodes(
      List<int>.generate(map.width, (x) => map.isInFov(x, y) ? 35 : 46),
    );
  });
}
