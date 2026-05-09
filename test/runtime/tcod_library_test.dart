import 'dart:ffi';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

void main() {
  group('default runtime', () {
    tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

    test('loads the default runtime lazily once per process', () {
      var loadCalls = 0;
      internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(() {
        loadCalls++;
        return internal_runtime.createTcodLibraryForTest(
          DynamicLibrary.process(),
        );
      });

      expect(loadCalls, 0);

      final first = internal_runtime.loadDefaultTcodLibrary();
      final second = internal_runtime.loadDefaultTcodLibrary();

      expect(loadCalls, 1);
      expect(identical(first, second), isTrue);
    });

    test('wraps missing symbol lookup with loaded source diagnostics', () {
      final library = internal_runtime.createTcodLibraryForTestWithSource(
        DynamicLibrary.process(),
        source: '/bundled/libtcod.so',
        sourceDescription: 'bundled asset: /bundled/libtcod.so',
      );
      final bindings = internal_runtime.tcodBindingsForLibrary(library);

      expect(
        () => bindings.TCOD_strdup(Pointer<Char>.fromAddress(0)),
        throwsA(
          isA<TcodLoadException>()
              .having(
                (error) => error.message,
                'message',
                allOf(
                  contains('TCOD_strdup'),
                  contains('bundled asset: /bundled/libtcod.so'),
                ),
              )
              .having(
                (error) => error.attemptedSources,
                'attemptedSources',
                equals(<String>['/bundled/libtcod.so']),
              )
              .having(
                (error) => error.attemptedSourceDescriptions,
                'attemptedSourceDescriptions',
                equals(<String>['bundled asset: /bundled/libtcod.so']),
              ),
        ),
      );
    });
  });
}
