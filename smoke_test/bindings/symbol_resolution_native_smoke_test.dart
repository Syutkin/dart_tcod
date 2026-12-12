import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'native symbol resolution smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test('resolves every generated function in the packaged libraries', () {
        final environment = resolveSmokeEnvironment();
        final libraries = _openSymbolResolutionLibraries(environment);

        final source = File('lib/src/bindings/tcod.g.dart').readAsStringSync();
        // Count lookups independently so changes in ffigen formatting fail loudly.
        final symbols = RegExp(
          r"'((?:TCOD|SDL)_\w+)'",
        ).allMatches(source).map((match) => match[1]!).toSet();
        expect(symbols, isNotEmpty);
        expect(symbols, hasLength('_lookup<'.allMatches(source).length));
        final missing = <String>[];
        for (final symbolName in symbols) {
          if (!libraries.any((library) => library.providesSymbol(symbolName))) {
            missing.add(symbolName);
          }
        }
        expect(missing, isEmpty);
      });
    },
  );
}

List<ffi.DynamicLibrary> _openSymbolResolutionLibraries(
  SmokeEnvironment environment,
) {
  final libraries = <ffi.DynamicLibrary>[
    ffi.DynamicLibrary.open(environment.host.packagedLibraryPath),
  ];

  libraries.add(
    ffi.DynamicLibrary.open(_packagedSdlLibraryPath(environment.host)),
  );

  return libraries;
}

String _packagedSdlLibraryPath(SmokeHost host) {
  final fileName = switch (host.platform.name) {
    'linux' => 'libSDL3.so.0',
    'macos' => 'libSDL3.dylib',
    'windows' => 'SDL3.dll',
    final platform => throw UnsupportedError(
      'Unsupported smoke platform: $platform',
    ),
  };
  return host.packagedLibraryUri
      .resolve(fileName)
      .toFilePath(windows: host.platform.name == 'windows');
}
