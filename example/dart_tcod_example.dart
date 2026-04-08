import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

void main(List<String> args) {
  final libraryPath = args.isEmpty ? null : args.first;

  try {
    final library = TcodLibrary.load(libraryPath: libraryPath);
    print('Successfully loaded libtcod: $library');
  } on TcodLoadException catch (error) {
    stderr.writeln('Failed to load libtcod.');
    stderr.writeln(error);
    stderr.writeln(
      'Pass a library path as the first argument, set DART_TCOD_LIB_PATH, or place bundled binaries under native/<platform>/.',
    );
    exitCode = 1;
  }
}
