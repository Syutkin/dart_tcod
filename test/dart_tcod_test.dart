import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/runtime_loader.dart';
import 'package:test/test.dart';
import 'dart:ffi';

void main() {
  group('dart_tcod package', () {
    test('can be imported', () {
      expect(TcodLibrary, isNotNull);
    });
  });

  group('RuntimeLoader', () {
    test('explicit path wins over environment and defaults', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => '/env/libtcod.so',
        isLinux: () => true,
      );

      loader.load(libraryPath: '/explicit/libtcod.so');

      expect(openedPaths, equals(<String>['/explicit/libtcod.so']));
    });

    test('environment path wins when explicit path is absent', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (name) =>
            name == 'DART_TCOD_LIB_PATH' ? '/env/libtcod.so' : null,
        isLinux: () => true,
      );

      loader.load();

      expect(openedPaths, equals(<String>['/env/libtcod.so']));
    });

    test('throws a load exception on unsupported platforms', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => DynamicLibrary.process(),
        readEnvironment: (_) => null,
        isLinux: () => false,
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.message,
            'message',
            contains('Linux only'),
          ),
        ),
      );
    });

    test('throws a load exception for an invalid explicit path', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => throw ArgumentError('missing library'),
        readEnvironment: (_) => null,
        isLinux: () => true,
      );

      expect(
        () => loader.load(libraryPath: '/missing/libtcod.so'),
        throwsA(
          isA<TcodLoadException>()
              .having(
                (error) => error.attemptedSources,
                'attemptedSources',
                equals(<String>['/missing/libtcod.so']),
              )
              .having(
                (error) => error.toString(),
                'toString',
                contains('/missing/libtcod.so'),
              ),
        ),
      );
    });

    test('includes attempted default names when default resolution fails', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          throw StateError('cannot open $path');
        },
        readEnvironment: (_) => null,
        isLinux: () => true,
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>()
              .having(
                (error) => error.attemptedSources,
                'attemptedSources',
                equals(<String>[
                  'libtcod.so',
                  'libtcod.so.1',
                  'libtcod.so.2',
                ]),
              )
              .having(
                (error) => error.toString(),
                'toString',https://github.com/libtcod/libtcod
                contains('libtcod.so.2'),
              ),
        ),
      );

      expect(
        openedPaths,
        equals(<String>['libtcod.so', 'libtcod.so.1', 'libtcod.so.2']),
      );
    });
  });
}
