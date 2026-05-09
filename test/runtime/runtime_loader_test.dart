import 'dart:ffi';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/runtime_loader.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:test/test.dart';

void main() {
  group('RuntimeLoader', () {
    test('explicit path wins over environment and defaults', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => '/env/libtcod.so',
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
        resolveExecutablePath: () => '',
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
            name == environmentLibraryPath ? '/env/libtcod.so' : null,
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
        resolveExecutablePath: () => '',
      );

      loader.load();

      expect(openedPaths, equals(<String>['/env/libtcod.so']));
    });

    test('current working directory candidates win over bundled assets', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.windows,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => r'C:\bundle\libtcod.dll',
        resolveCurrentDirectory: () => r'C:\workspace',
        resolveExecutablePath: () => '',
      );

      loader.load();

      expect(openedPaths, equals(<String>[r'C:\workspace\libtcod.dll']));
    });

    test('bundled native asset wins when cwd candidates fail', () {
      final openedPaths = <String>[];
      const cwdCandidates = <String>[
        '/cwd/libtcod.so',
        '/cwd/libtcod.so.1',
        '/cwd/libtcod.so.2',
        '/cwd/libtcod.so.2.2.2',
      ];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          if (cwdCandidates.contains(path)) {
            throw StateError('cannot open $path');
          }
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
        resolveCurrentDirectory: () => '/cwd',
        resolveExecutablePath: () => '',
      );

      loader.load();

      expect(
        openedPaths,
        equals(<String>[
          '/cwd/libtcod.so',
          '/cwd/libtcod.so.1',
          '/cwd/libtcod.so.2',
          '/cwd/libtcod.so.2.2.2',
          '/bundled/libtcod.so',
        ]),
      );
    });

    test(
      'labels bundled asset and system fallback attempts distinctly on failure',
      () {
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) => throw StateError('cannot open $path'),
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.linux,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
          resolveCurrentDirectory: () => '',
          resolveExecutablePath: () => '',
        );

        expect(
          loader.load,
          throwsA(
            isA<TcodLoadException>()
                .having(
                  (error) => error.attemptedSources,
                  'attemptedSources',
                  equals(<String>[
                    '/bundled/libtcod.so',
                    'libtcod.so',
                    'libtcod.so.1',
                    'libtcod.so.2',
                    'libtcod.so.2.2.2',
                  ]),
                )
                .having(
                  (error) => error.attemptedSourceDescriptions,
                  'attemptedSourceDescriptions',
                  equals(<String>[
                    'bundled asset: /bundled/libtcod.so',
                    'system fallback: libtcod.so',
                    'system fallback: libtcod.so.1',
                    'system fallback: libtcod.so.2',
                    'system fallback: libtcod.so.2.2.2',
                  ]),
                )
                .having(
                  (error) => error.toString(),
                  'toString',
                  allOf(
                    contains('bundled asset: /bundled/libtcod.so'),
                    contains('system fallback: libtcod.so'),
                  ),
                ),
          ),
        );
      },
    );

    test('executable directory candidates win when cwd candidates fail', () {
      final openedPaths = <String>[];
      const cwdCandidates = <String>[
        '/cwd/libtcod.so',
        '/cwd/libtcod.so.1',
        '/cwd/libtcod.so.2',
        '/cwd/libtcod.so.2.2.2',
      ];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          if (cwdCandidates.contains(path)) {
            throw StateError('cannot open $path');
          }
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
        resolveCurrentDirectory: () => '/cwd',
        resolveExecutablePath: () => '/workspace/build/bundle/bin/main',
      );

      loader.load();

      expect(
        openedPaths,
        equals(<String>[
          '/cwd/libtcod.so',
          '/cwd/libtcod.so.1',
          '/cwd/libtcod.so.2',
          '/cwd/libtcod.so.2.2.2',
          '/workspace/build/bundle/bin/libtcod.so',
        ]),
      );
    });

    test(
      'executable sibling lib candidates win when earlier candidates fail',
      () {
        final openedPaths = <String>[];
        const earlierCandidates = <String>[
          '/cwd/libtcod.so',
          '/cwd/libtcod.so.1',
          '/cwd/libtcod.so.2',
          '/cwd/libtcod.so.2.2.2',
          '/workspace/build/bundle/bin/libtcod.so',
          '/workspace/build/bundle/bin/libtcod.so.1',
          '/workspace/build/bundle/bin/libtcod.so.2',
          '/workspace/build/bundle/bin/libtcod.so.2.2.2',
        ];
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) {
            openedPaths.add(path);
            if (earlierCandidates.contains(path)) {
              throw StateError('cannot open $path');
            }
            return DynamicLibrary.process();
          },
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.linux,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
          resolveCurrentDirectory: () => '/cwd',
          resolveExecutablePath: () => '/workspace/build/bundle/bin/main',
        );

        loader.load();

        expect(
          openedPaths,
          equals(<String>[
            '/cwd/libtcod.so',
            '/cwd/libtcod.so.1',
            '/cwd/libtcod.so.2',
            '/cwd/libtcod.so.2.2.2',
            '/workspace/build/bundle/bin/libtcod.so',
            '/workspace/build/bundle/bin/libtcod.so.1',
            '/workspace/build/bundle/bin/libtcod.so.2',
            '/workspace/build/bundle/bin/libtcod.so.2.2.2',
            '/workspace/build/bundle/lib/libtcod.so',
          ]),
        );
      },
    );

    test('throws a load exception on unsupported platforms', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => DynamicLibrary.process(),
        readEnvironment: (_) => null,
        detectPlatform: () => null,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
        resolveExecutablePath: () => '',
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.message,
            'message',
            contains('Linux, macOS, and Windows only'),
          ),
        ),
      );
    });

    test('throws a load exception for an invalid explicit path', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => throw ArgumentError('missing library'),
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
        resolveExecutablePath: () => '',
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

    test(
      'preserves transitive dependency message for explicit path failures',
      () {
        final loader = RuntimeLoader(
          openDynamicLibrary: (_) => throw StateError(
            'libSDL3.so: cannot open shared object file: No such file or directory',
          ),
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.linux,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => null,
          resolveExecutablePath: () => '',
        );

        expect(
          () => loader.load(libraryPath: '/app/libtcod.so'),
          throwsA(
            isA<TcodLoadException>()
                .having(
                  (error) => error.attemptedSources,
                  'attemptedSources',
                  equals(<String>['/app/libtcod.so']),
                )
                .having(
                  (error) => error.attemptedFailureDescriptions,
                  'attemptedFailureDescriptions',
                  contains(
                    contains('libSDL3.so: cannot open shared object file'),
                  ),
                )
                .having(
                  (error) => error.toString(),
                  'toString',
                  allOf(
                    contains('explicit path: /app/libtcod.so'),
                    contains('libSDL3.so'),
                  ),
                ),
          ),
        );
      },
    );

    test(
      'includes attempted Linux default names when default resolution fails',
      () {
        final openedPaths = <String>[];
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) {
            openedPaths.add(path);
            throw StateError('cannot open $path');
          },
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.linux,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => null,
          resolveCurrentDirectory: () => '',
          resolveExecutablePath: () => '',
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
                    'libtcod.so.2.2.2',
                  ]),
                )
                .having(
                  (error) => error.toString(),
                  'toString',
                  contains('libtcod.so.2'),
                ),
          ),
        );

        expect(
          openedPaths,
          equals(<String>[
            'libtcod.so',
            'libtcod.so.1',
            'libtcod.so.2',
            'libtcod.so.2.2.2',
          ]),
        );
      },
    );

    test(
      'preserves bundled transitive dependency failure after fallback attempts',
      () {
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) {
            if (path == '/bundled/libtcod.so') {
              throw StateError(
                'libSDL3.so: cannot open shared object file: No such file or directory',
              );
            }
            throw StateError('cannot open $path');
          },
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.linux,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
          resolveCurrentDirectory: () => '',
          resolveExecutablePath: () => '',
        );

        expect(
          loader.load,
          throwsA(
            isA<TcodLoadException>()
                .having(
                  (error) => error.attemptedSources,
                  'attemptedSources',
                  equals(<String>[
                    '/bundled/libtcod.so',
                    'libtcod.so',
                    'libtcod.so.1',
                    'libtcod.so.2',
                    'libtcod.so.2.2.2',
                  ]),
                )
                .having(
                  (error) => error.attemptedSourceDescriptions,
                  'attemptedSourceDescriptions',
                  contains('bundled asset: /bundled/libtcod.so'),
                )
                .having(
                  (error) => error.attemptedSourceDescriptions,
                  'attemptedSourceDescriptions',
                  contains('system fallback: libtcod.so'),
                )
                .having(
                  (error) => error.toString(),
                  'toString',
                  allOf(
                    contains('bundled asset: /bundled/libtcod.so'),
                    contains('system fallback: libtcod.so'),
                    contains('libSDL3.so'),
                  ),
                ),
          ),
        );
      },
    );

    test(
      'includes attempted macOS default names when default resolution fails',
      () {
        final openedPaths = <String>[];
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) {
            openedPaths.add(path);
            throw StateError('cannot open $path');
          },
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.macos,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => null,
          resolveCurrentDirectory: () => '',
          resolveExecutablePath: () => '',
        );

        expect(
          loader.load,
          throwsA(
            isA<TcodLoadException>().having(
              (error) => error.attemptedSources,
              'attemptedSources',
              equals(<String>[
                'libtcod.dylib',
                'libtcod.1.dylib',
                'libtcod.2.dylib',
                'libtcod.2.2.2.dylib',
              ]),
            ),
          ),
        );

        expect(
          openedPaths,
          equals(<String>[
            'libtcod.dylib',
            'libtcod.1.dylib',
            'libtcod.2.dylib',
            'libtcod.2.2.2.dylib',
          ]),
        );
      },
    );

    test(
      'preserves transitive dependency message for system fallback failures',
      () {
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) => throw StateError(
            path == 'tcod.dll' ? 'SDL3.dll was not found' : 'cannot open $path',
          ),
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.windows,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => null,
          resolveCurrentDirectory: () => '',
          resolveExecutablePath: () => '',
        );

        expect(
          loader.load,
          throwsA(
            isA<TcodLoadException>()
                .having(
                  (error) => error.attemptedSources,
                  'attemptedSources',
                  equals(<String>['libtcod.dll', 'tcod.dll']),
                )
                .having(
                  (error) => error.toString(),
                  'toString',
                  allOf(
                    contains('system fallback: tcod.dll'),
                    contains('SDL3.dll was not found'),
                  ),
                ),
          ),
        );
      },
    );

    test(
      'includes attempted Windows default names when default resolution fails',
      () {
        final openedPaths = <String>[];
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) {
            openedPaths.add(path);
            throw StateError('cannot open $path');
          },
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.windows,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => null,
          resolveCurrentDirectory: () => '',
          resolveExecutablePath: () => '',
        );

        expect(
          loader.load,
          throwsA(
            isA<TcodLoadException>().having(
              (error) => error.attemptedSources,
              'attemptedSources',
              equals(<String>['libtcod.dll', 'tcod.dll']),
            ),
          ),
        );

        expect(openedPaths, equals(<String>['libtcod.dll', 'tcod.dll']));
      },
    );

    test('tries current working directory candidates before system names', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          throw StateError('cannot open $path');
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
        resolveCurrentDirectory: () => '/workspace/app',
        resolveExecutablePath: () => '',
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.attemptedSources,
            'attemptedSources',
            equals(<String>[
              '/workspace/app/libtcod.so',
              '/workspace/app/libtcod.so.1',
              '/workspace/app/libtcod.so.2',
              '/workspace/app/libtcod.so.2.2.2',
              'libtcod.so',
              'libtcod.so.1',
              'libtcod.so.2',
              'libtcod.so.2.2.2',
            ]),
          ),
        ),
      );

      expect(
        openedPaths,
        equals(<String>[
          '/workspace/app/libtcod.so',
          '/workspace/app/libtcod.so.1',
          '/workspace/app/libtcod.so.2',
          '/workspace/app/libtcod.so.2.2.2',
          'libtcod.so',
          'libtcod.so.1',
          'libtcod.so.2',
          'libtcod.so.2.2.2',
        ]),
      );
    });

    test('deduplicates exact candidates while preserving first-seen order', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          throw StateError('cannot open $path');
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
        resolveCurrentDirectory: () => '/workspace/build/bundle/bin',
        resolveExecutablePath: () => '/workspace/build/bundle/bin/main',
      );

      const expectedCandidates = <String>[
        '/workspace/build/bundle/bin/libtcod.so',
        '/workspace/build/bundle/bin/libtcod.so.1',
        '/workspace/build/bundle/bin/libtcod.so.2',
        '/workspace/build/bundle/bin/libtcod.so.2.2.2',
        '/workspace/build/bundle/lib/libtcod.so',
        '/workspace/build/bundle/lib/libtcod.so.1',
        '/workspace/build/bundle/lib/libtcod.so.2',
        '/workspace/build/bundle/lib/libtcod.so.2.2.2',
        'libtcod.so',
        'libtcod.so.1',
        'libtcod.so.2',
        'libtcod.so.2.2.2',
      ];

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.attemptedSources,
            'attemptedSources',
            equals(expectedCandidates),
          ),
        ),
      );

      expect(openedPaths, equals(expectedCandidates));
    });

    test(
      'labels current and executable directory attempts distinctly on failure',
      () {
        final loader = RuntimeLoader(
          openDynamicLibrary: (path) => throw StateError('cannot open $path'),
          readEnvironment: (_) => null,
          detectPlatform: () => DesktopPlatform.linux,
          detectArchitecture: () => DesktopArchitecture.x64,
          resolveBundledLibrary: (_, _) => null,
          resolveCurrentDirectory: () => '/cwd',
          resolveExecutablePath: () => '/workspace/bin/main',
        );

        expect(
          loader.load,
          throwsA(
            isA<TcodLoadException>().having(
              (error) => error.toString(),
              'toString',
              allOf(
                contains('current working directory: /cwd/libtcod.so'),
                contains('executable directory: /workspace/bin/libtcod.so'),
                contains(
                  'executable sibling lib directory: /workspace/lib/libtcod.so',
                ),
              ),
            ),
          ),
        );
      },
    );
  });
}
