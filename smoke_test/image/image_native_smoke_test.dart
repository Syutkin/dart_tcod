import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _imageRelativePath = 'libtcod/data/img/circle.png';

void main() {
  group(
    'native image smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('copies RGBA to an independent native RGB image', () {
        _configureNativeRuntime();
        final rgba = TcodRgbaImage.create(width: 2, height: 1)
          ..setPixel(1, 0, const TcodRgbaColor(r: 20, g: 30, b: 40, a: 128));
        final native = rgba.toTcodImage();
        addTearDown(native.dispose);
        expect(native.getPixel(1, 0), const TcodColor(r: 20, g: 30, b: 40));
        expect(rgba.getPixel(1, 0).a, 128);
      });

      test('loads, mutates, transforms, and saves a fixture image', () {
        _configureNativeRuntime();
        final environment = resolveSmokeEnvironment();
        final imagePath = Directory.current.uri
            .resolve(_imageRelativePath)
            .toFilePath(windows: environment.host.platform.name == 'windows');
        final imageFile = File(imagePath);
        expect(imageFile.existsSync(), isTrue);

        final outputDirectory = Directory.systemTemp.createTempSync(
          'dart_tcod_image_smoke_',
        );
        addTearDown(() {
          if (outputDirectory.existsSync()) {
            outputDirectory.deleteSync(recursive: true);
          }
        });

        final image = TcodImage.load(imagePath);
        addTearDown(image.dispose);

        final originalSize = image.size;
        expect(originalSize.width, greaterThan(0));
        expect(originalSize.height, greaterThan(0));

        image.putPixel(0, 0, const TcodColor(r: 12, g: 34, b: 56));
        expect(image.getPixel(0, 0), const TcodColor(r: 12, g: 34, b: 56));
        expect(image.getAlpha(0, 0), 255);
        image.setKeyColor(const TcodColor(r: 12, g: 34, b: 56));
        expect(image.isPixelTransparent(0, 0), isTrue);

        image.invert();
        image.flipHorizontal();
        image.flipVertical();
        image.rotate90(1);
        image.scale(width: 4, height: 4);
        expect(image.size, (width: 4, height: 4));
        image.getMipmapPixel(left: 0, top: 0, right: 4, bottom: 4);

        final outputPath = outputDirectory.uri
            .resolve('image_out.png')
            .toFilePath(windows: environment.host.platform.name == 'windows');
        image.save(outputPath);
        expect(File(outputPath).existsSync(), isTrue);
      });

      test('blits an image as 2x2 semigraphic tiles', () {
        _configureNativeRuntime();

        final image = TcodImage.create(width: 2, height: 2);
        addTearDown(image.dispose);
        image.putPixel(0, 0, const TcodColor(r: 0, g: 0, b: 0));
        image.putPixel(1, 0, const TcodColor(r: 255, g: 0, b: 0));
        image.putPixel(0, 1, const TcodColor(r: 0, g: 0, b: 0));
        image.putPixel(1, 1, const TcodColor(r: 0, g: 0, b: 0));

        final console = TcodConsole.create(width: 1, height: 1);
        addTearDown(console.dispose);

        image.blit2x(console);

        expect(
          console.tilesRgb[0][0],
          const TcodConsoleTile(
            codePoint: 0x259D,
            foreground: TcodColor(r: 255, g: 0, b: 0),
            background: TcodColor(r: 0, g: 0, b: 0),
          ),
        );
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
