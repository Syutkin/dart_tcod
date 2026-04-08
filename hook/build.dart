import 'package:hooks/hooks.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    // Bundled desktop libtcod assets will be produced here in a later slice.
    // The hook is added now so the package structure is ready for native assets.
  });
}
