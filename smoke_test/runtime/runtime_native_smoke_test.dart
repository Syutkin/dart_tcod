import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

/// Enables the opt-in smoke suite for opening vendored `libtcod`.
///
/// These tests live under `smoke_test/` on purpose so ordinary `dart test`
/// runs stay focused on deterministic unit coverage. They depend on a
/// host-compatible native binary under `tcod/` and intentionally exercise real
/// dynamic-library loading.
///
/// Run them explicitly with:
/// `DART_TCOD_NATIVE_SMOKE=1 dart test smoke_test/runtime/runtime_native_smoke_test.dart`
///
/// Or include the whole smoke suite with:
/// `DART_TCOD_NATIVE_SMOKE=1 dart test smoke_test`
void main() {
  group(
    'native bundled runtime smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test('explicit packaged path opens', () {
        final environment = resolveSmokeEnvironment();

        final library = internal_runtime.TcodLibrary.load(
          libraryPath: environment.host.packagedLibraryPath,
        );

        expect(library, isA<internal_runtime.TcodLibrary>());
      });

      test('default loader opens vendored packaged path', () {
        final environment = resolveSmokeEnvironment();
        internal_runtime.debugResetDefaultTcodRuntimeForTest();
        final library = internal_runtime.loadDefaultTcodLibrary();

        expect(
          internal_runtime.debugTcodLibrarySourceDescriptionForTest(library),
          'bundled asset: ${environment.host.packagedLibraryPath}',
          reason: environment.host.packagedLibraryPath,
        );
      });
    },
  );
}
