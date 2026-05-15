import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/console/src/tcod_console.dart'
    as console_internal;
import 'package:dart_tcod/src/image/src/tcod_image.dart' as image_internal;
import 'package:test/test.dart';

void main() {
  group('TcodImage', () {
    test('create validates dimensions and owns native lifecycle', () {
      ffi.Pointer<bindings.TCOD_Image>? deletedPointer;
      final image = image_internal.createTcodImageForTest(
        width: 5,
        height: 4,
        createNativeImage: ({required width, required height}) {
          expect((width: width, height: height), (width: 5, height: 4));
          return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA01);
        },
        deleteNativeImage: (nativeImage) {
          deletedPointer = nativeImage;
        },
      );

      expect(image.size, (width: 5, height: 4));
      image.dispose();
      image.dispose();

      expect(deletedPointer?.address, 0xA01);
      expect(() => image.size, throwsA(isA<TcodDisposedException>()));
      expect(
        () => image_internal.createTcodImageForTest(
          width: 0,
          height: 4,
          createNativeImage: ({required width, required height}) {
            return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA02);
          },
          deleteNativeImage: (_) {},
        ),
        throwsA(isA<RangeError>()),
      );
    });

    test('fromRgbPixels routes row-major pixels into a native image', () {
      ({int width, int height})? createArgs;
      final putPixels = <({int x, int y, TcodColor color})>[];
      final image = image_internal.createTcodImageFromRgbPixelsForTest(
        width: 2,
        height: 2,
        pixels: const <TcodColor>[
          TcodColor(r: 1, g: 2, b: 3),
          TcodColor(r: 4, g: 5, b: 6),
          TcodColor(r: 7, g: 8, b: 9),
          TcodColor(r: 10, g: 11, b: 12),
        ],
        createNativeImage: ({required width, required height}) {
          createArgs = (width: width, height: height);
          return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA20);
        },
        deleteNativeImage: (_) {},
        putNativePixel: (nativeImage, x, y, color) {
          expect(nativeImage.address, 0xA20);
          putPixels.add((x: x, y: y, color: color));
        },
      );

      expect(image.size, (width: 2, height: 2));
      expect(createArgs, (width: 2, height: 2));
      expect(putPixels, const <({int x, int y, TcodColor color})>[
        (x: 0, y: 0, color: TcodColor(r: 1, g: 2, b: 3)),
        (x: 1, y: 0, color: TcodColor(r: 4, g: 5, b: 6)),
        (x: 0, y: 1, color: TcodColor(r: 7, g: 8, b: 9)),
        (x: 1, y: 1, color: TcodColor(r: 10, g: 11, b: 12)),
      ]);
    });

    test('fromRgbRows derives dimensions and routes row colors', () {
      ({int width, int height})? createArgs;
      final putPixels = <({int x, int y, TcodColor color})>[];
      final image = image_internal.createTcodImageFromRgbRowsForTest(
        rows: const <List<TcodColor>>[
          <TcodColor>[
            TcodColor(r: 1, g: 2, b: 3),
            TcodColor(r: 4, g: 5, b: 6),
            TcodColor(r: 7, g: 8, b: 9),
          ],
          <TcodColor>[
            TcodColor(r: 10, g: 11, b: 12),
            TcodColor(r: 13, g: 14, b: 15),
            TcodColor(r: 16, g: 17, b: 18),
          ],
        ],
        createNativeImage: ({required width, required height}) {
          createArgs = (width: width, height: height);
          return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA21);
        },
        deleteNativeImage: (_) {},
        putNativePixel: (nativeImage, x, y, color) {
          putPixels.add((x: x, y: y, color: color));
        },
      );

      expect(image.size, (width: 3, height: 2));
      expect(createArgs, (width: 3, height: 2));
      expect(putPixels, const <({int x, int y, TcodColor color})>[
        (x: 0, y: 0, color: TcodColor(r: 1, g: 2, b: 3)),
        (x: 1, y: 0, color: TcodColor(r: 4, g: 5, b: 6)),
        (x: 2, y: 0, color: TcodColor(r: 7, g: 8, b: 9)),
        (x: 0, y: 1, color: TcodColor(r: 10, g: 11, b: 12)),
        (x: 1, y: 1, color: TcodColor(r: 13, g: 14, b: 15)),
        (x: 2, y: 1, color: TcodColor(r: 16, g: 17, b: 18)),
      ]);
    });

    test(
      'fromRgbPixels validates dimensions and count before native calls',
      () {
        var createCalls = 0;

        TcodImage create({
          required int width,
          required int height,
          required List<TcodColor> pixels,
        }) {
          return image_internal.createTcodImageFromRgbPixelsForTest(
            width: width,
            height: height,
            pixels: pixels,
            createNativeImage: ({required width, required height}) {
              createCalls += 1;
              return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA22);
            },
            deleteNativeImage: (_) {},
          );
        }

        expect(
          () => create(width: 0, height: 1, pixels: const <TcodColor>[]),
          throwsA(isA<RangeError>()),
        );
        expect(
          () => create(
            width: 1,
            height: 2,
            pixels: const <TcodColor>[TcodColor(r: 1, g: 2, b: 3)],
          ),
          throwsA(isA<ArgumentError>()),
        );
        expect(createCalls, 0);
      },
    );

    test('fromRgbRows validates row shape before native calls', () {
      var createCalls = 0;

      TcodImage create(List<List<TcodColor>> rows) {
        return image_internal.createTcodImageFromRgbRowsForTest(
          rows: rows,
          createNativeImage: ({required width, required height}) {
            createCalls += 1;
            return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA23);
          },
          deleteNativeImage: (_) {},
        );
      }

      expect(
        () => create(const <List<TcodColor>>[]),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => create(const <List<TcodColor>>[<TcodColor>[]]),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => create(const <List<TcodColor>>[
          <TcodColor>[TcodColor(r: 1, g: 2, b: 3)],
          <TcodColor>[TcodColor(r: 4, g: 5, b: 6), TcodColor(r: 7, g: 8, b: 9)],
        ]),
        throwsA(isA<ArgumentError>()),
      );
      expect(createCalls, 0);
    });

    test('fromRgbPixels deletes native image when filling fails', () {
      ffi.Pointer<bindings.TCOD_Image>? deletedPointer;
      expect(
        () => image_internal.createTcodImageFromRgbPixelsForTest(
          width: 2,
          height: 1,
          pixels: const <TcodColor>[
            TcodColor(r: 1, g: 2, b: 3),
            TcodColor(r: 4, g: 5, b: 6),
          ],
          createNativeImage: ({required width, required height}) {
            return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA24);
          },
          deleteNativeImage: (nativeImage) {
            deletedPointer = nativeImage;
          },
          putNativePixel: (nativeImage, x, y, color) {
            if (x == 1) {
              throw StateError('fill failed');
            }
          },
        ),
        throwsA(isA<StateError>()),
      );

      expect(deletedPointer?.address, 0xA24);
    });

    test('pixel methods validate coordinates and route colors', () {
      ({int x, int y, TcodColor color})? putPixelArgs;
      final image = _createTestImage(
        getNativePixel: (nativeImage, x, y) {
          expect(nativeImage.address, 0xA10);
          expect((x: x, y: y), (x: 1, y: 2));
          return const TcodColor(r: 3, g: 4, b: 5);
        },
        getNativeMipmapPixel:
            (
              nativeImage, {
              required left,
              required top,
              required right,
              required bottom,
            }) {
              expect(
                (left: left, top: top, right: right, bottom: bottom),
                (left: 0.0, top: 0.0, right: 2.0, bottom: 2.0),
              );
              return const TcodColor(r: 6, g: 7, b: 8);
            },
        getNativeAlpha: (nativeImage, x, y) {
          expect((x: x, y: y), (x: 2, y: 1));
          return 255;
        },
        putNativePixel: (nativeImage, x, y, color) {
          putPixelArgs = (x: x, y: y, color: color);
        },
      );

      expect(image.getPixel(1, 2), const TcodColor(r: 3, g: 4, b: 5));
      expect(
        image.getMipmapPixel(left: 0, top: 0, right: 2, bottom: 2),
        const TcodColor(r: 6, g: 7, b: 8),
      );
      expect(image.getAlpha(2, 1), 255);
      image.putPixel(3, 2, const TcodColor(r: 9, g: 10, b: 11));
      expect(putPixelArgs, (
        x: 3,
        y: 2,
        color: const TcodColor(r: 9, g: 10, b: 11),
      ));

      expect(() => image.getPixel(-1, 0), throwsA(isA<RangeError>()));
      expect(() => image.getAlpha(5, 0), throwsA(isA<RangeError>()));
      expect(
        () => image.getMipmapPixel(left: 0, top: 0, right: 6, bottom: 1),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('transform methods route to native callbacks', () {
      final calls = <String>[];
      final image = _createTestImage(
        clearNativeImage: (nativeImage, color) {
          calls.add('clear:$color');
        },
        invertNativeImage: (_) => calls.add('invert'),
        flipNativeImageHorizontal: (_) => calls.add('hflip'),
        rotateNativeImage90: (_, rotations) => calls.add('rotate:$rotations'),
        flipNativeImageVertical: (_) => calls.add('vflip'),
        scaleNativeImage: (_, {required width, required height}) {
          calls.add('scale:$width:$height');
        },
        saveNativeImage: (_, path) => calls.add('save:$path'),
        setNativeKeyColor: (_, color) => calls.add('key:$color'),
        isNativePixelTransparent: (_, x, y) {
          calls.add('transparent:$x:$y');
          return true;
        },
      );

      image.clear(const TcodColor(r: 1, g: 2, b: 3));
      image.invert();
      image.flipHorizontal();
      image.rotate90(2);
      image.flipVertical();
      image.scale(width: 7, height: 8);
      image.save('out.bmp');
      image.setKeyColor(const TcodColor(r: 4, g: 5, b: 6));
      expect(image.isPixelTransparent(1, 1), isTrue);

      expect(calls, <String>[
        'clear:TcodColor(r: 1, g: 2, b: 3)',
        'invert',
        'hflip',
        'rotate:2',
        'vflip',
        'scale:7:8',
        'save:out.bmp',
        'key:TcodColor(r: 4, g: 5, b: 6)',
        'transparent:1:1',
      ]);
      expect(
        () => image.scale(width: 0, height: 1),
        throwsA(isA<RangeError>()),
      );
    });

    test('console methods route image and console native pointers', () {
      ({int imageAddress, int consoleAddress})? refreshArgs;
      ({
        int imageAddress,
        int consoleAddress,
        double x,
        double y,
        TcodBackgroundFlag backgroundFlag,
        double scaleX,
        double scaleY,
        double angle,
      })?
      blitArgs;
      ({
        int imageAddress,
        int consoleAddress,
        int x,
        int y,
        int width,
        int height,
        TcodBackgroundFlag backgroundFlag,
      })?
      blitRectArgs;
      ({
        int imageAddress,
        int consoleAddress,
        int x,
        int y,
        int sourceX,
        int sourceY,
        int width,
        int height,
      })?
      blit2xArgs;
      final console = console_internal.createTcodConsoleForTest(
        width: 10,
        height: 6,
        createNativeConsole: ({required width, required height}) {
          return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC10);
        },
        deleteNativeConsole: (_) {},
      );
      final image = _createTestImage(
        refreshNativeConsole: (nativeImage, nativeConsole) {
          refreshArgs = (
            imageAddress: nativeImage.address,
            consoleAddress: nativeConsole.address,
          );
        },
        blitNativeImage:
            (
              nativeImage,
              nativeConsole, {
              required x,
              required y,
              required backgroundFlag,
              required scaleX,
              required scaleY,
              required angle,
            }) {
              blitArgs = (
                imageAddress: nativeImage.address,
                consoleAddress: nativeConsole.address,
                x: x,
                y: y,
                backgroundFlag: backgroundFlag,
                scaleX: scaleX,
                scaleY: scaleY,
                angle: angle,
              );
            },
        blitNativeImageRect:
            (
              nativeImage,
              nativeConsole, {
              required x,
              required y,
              required width,
              required height,
              required backgroundFlag,
            }) {
              blitRectArgs = (
                imageAddress: nativeImage.address,
                consoleAddress: nativeConsole.address,
                x: x,
                y: y,
                width: width,
                height: height,
                backgroundFlag: backgroundFlag,
              );
            },
        blitNativeImage2x:
            (
              nativeImage,
              nativeConsole, {
              required x,
              required y,
              required sourceX,
              required sourceY,
              required width,
              required height,
            }) {
              blit2xArgs = (
                imageAddress: nativeImage.address,
                consoleAddress: nativeConsole.address,
                x: x,
                y: y,
                sourceX: sourceX,
                sourceY: sourceY,
                width: width,
                height: height,
              );
            },
      );

      image.refreshFromConsole(console);
      image.blit(
        console,
        x: 1.5,
        y: 2.5,
        backgroundFlag: TcodBackgroundFlag.add,
        scaleX: 1.25,
        scaleY: 2,
        angle: 0.5,
      );
      image.blitRect(
        console,
        x: 1,
        y: 2,
        width: -1,
        height: -1,
        backgroundFlag: TcodBackgroundFlag.multiply,
      );
      image.blit2x(console);
      expect(blit2xArgs, (
        imageAddress: 0xA10,
        consoleAddress: 0xC10,
        x: 0,
        y: 0,
        sourceX: 0,
        sourceY: 0,
        width: -1,
        height: -1,
      ));
      blit2xArgs = null;
      image.blit2x(console, x: 4, y: 5, sourceX: 1, width: 3);

      expect(refreshArgs, (imageAddress: 0xA10, consoleAddress: 0xC10));
      expect(blitArgs, (
        imageAddress: 0xA10,
        consoleAddress: 0xC10,
        x: 1.5,
        y: 2.5,
        backgroundFlag: TcodBackgroundFlag.add,
        scaleX: 1.25,
        scaleY: 2,
        angle: 0.5,
      ));
      expect(blitRectArgs, (
        imageAddress: 0xA10,
        consoleAddress: 0xC10,
        x: 1,
        y: 2,
        width: -1,
        height: -1,
        backgroundFlag: TcodBackgroundFlag.multiply,
      ));
      expect(blit2xArgs, (
        imageAddress: 0xA10,
        consoleAddress: 0xC10,
        x: 4,
        y: 5,
        sourceX: 1,
        sourceY: 0,
        width: 3,
        height: -1,
      ));
      expect(
        () => image.blit(console, x: 1, y: 1, scaleX: 0),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => image.blitRect(console, x: 1, y: 1, width: 0, height: 1),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => image.blit2x(console, sourceX: -1),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => image.blit2x(console, sourceX: 1),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => image.blit2x(console, sourceX: 4, width: 2),
        throwsA(isA<RangeError>()),
      );
      expect(() => image.blit2x(console, width: 0), throwsA(isA<RangeError>()));
      image.dispose();
      expect(
        () => image.blit2x(console),
        throwsA(isA<TcodDisposedException>()),
      );
      final disposedConsole = console_internal.createTcodConsoleForTest(
        width: 10,
        height: 6,
        createNativeConsole: ({required width, required height}) {
          return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC11);
        },
        deleteNativeConsole: (_) {},
      )..dispose();
      final liveImage = _createTestImage();
      expect(
        () => liveImage.blit2x(disposedConsole),
        throwsA(isA<TcodDisposedException>()),
      );
    });
  });
}

TcodImage _createTestImage({
  image_internal.GetNativeImageSizeCallback? getNativeSize,
  image_internal.RefreshNativeConsoleImageCallback refreshNativeConsole =
      _noopRefresh,
  image_internal.NativeImageColorCallback clearNativeImage = _noopColor,
  image_internal.NativeImageVoidCallback invertNativeImage = _noopVoid,
  image_internal.NativeImageVoidCallback flipNativeImageHorizontal = _noopVoid,
  image_internal.NativeImageRotateCallback rotateNativeImage90 = _noopRotate,
  image_internal.NativeImageVoidCallback flipNativeImageVertical = _noopVoid,
  image_internal.NativeImageScaleCallback scaleNativeImage = _noopScale,
  image_internal.NativeImageSaveCallback saveNativeImage = _noopSave,
  image_internal.NativeImageGetPixelCallback getNativePixel = _noopGetPixel,
  image_internal.NativeImageGetMipmapPixelCallback getNativeMipmapPixel =
      _noopGetMipmapPixel,
  image_internal.NativeImageGetAlphaCallback getNativeAlpha = _noopGetAlpha,
  image_internal.NativeImagePutPixelCallback putNativePixel = _noopPutPixel,
  image_internal.NativeImageColorCallback setNativeKeyColor = _noopColor,
  image_internal.NativeImageTransparencyCallback isNativePixelTransparent =
      _noopTransparent,
  image_internal.NativeImageBlitCallback blitNativeImage = _noopBlit,
  image_internal.NativeImageBlitRectCallback blitNativeImageRect =
      _noopBlitRect,
  image_internal.NativeImageBlit2xCallback blitNativeImage2x = _noopBlit2x,
}) {
  return image_internal.createTcodImageForTest(
    width: 5,
    height: 4,
    createNativeImage: ({required width, required height}) {
      return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA10);
    },
    deleteNativeImage: (_) {},
    getNativeSize: getNativeSize,
    refreshNativeConsole: refreshNativeConsole,
    clearNativeImage: clearNativeImage,
    invertNativeImage: invertNativeImage,
    flipNativeImageHorizontal: flipNativeImageHorizontal,
    rotateNativeImage90: rotateNativeImage90,
    flipNativeImageVertical: flipNativeImageVertical,
    scaleNativeImage: scaleNativeImage,
    saveNativeImage: saveNativeImage,
    getNativePixel: getNativePixel,
    getNativeMipmapPixel: getNativeMipmapPixel,
    getNativeAlpha: getNativeAlpha,
    putNativePixel: putNativePixel,
    setNativeKeyColor: setNativeKeyColor,
    isNativePixelTransparent: isNativePixelTransparent,
    blitNativeImage: blitNativeImage,
    blitNativeImageRect: blitNativeImageRect,
    blitNativeImage2x: blitNativeImage2x,
  );
}

void _noopRefresh(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole,
) {}

void _noopColor(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  TcodColor color,
) {}

void _noopVoid(ffi.Pointer<bindings.TCOD_Image> nativeImage) {}

void _noopRotate(ffi.Pointer<bindings.TCOD_Image> nativeImage, int rotations) {}

void _noopScale(
  ffi.Pointer<bindings.TCOD_Image> nativeImage, {
  required int width,
  required int height,
}) {}

void _noopSave(ffi.Pointer<bindings.TCOD_Image> nativeImage, String path) {}

TcodColor _noopGetPixel(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
) {
  return const TcodColor(r: 0, g: 0, b: 0);
}

TcodColor _noopGetMipmapPixel(
  ffi.Pointer<bindings.TCOD_Image> nativeImage, {
  required double left,
  required double top,
  required double right,
  required double bottom,
}) {
  return const TcodColor(r: 0, g: 0, b: 0);
}

int _noopGetAlpha(ffi.Pointer<bindings.TCOD_Image> nativeImage, int x, int y) {
  return 255;
}

void _noopPutPixel(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
  TcodColor color,
) {}

bool _noopTransparent(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
) {
  return false;
}

void _noopBlit(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
  required double x,
  required double y,
  required TcodBackgroundFlag backgroundFlag,
  required double scaleX,
  required double scaleY,
  required double angle,
}) {}

void _noopBlitRect(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
  required int x,
  required int y,
  required int width,
  required int height,
  required TcodBackgroundFlag backgroundFlag,
}) {}

void _noopBlit2x(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
  required int x,
  required int y,
  required int sourceX,
  required int sourceY,
  required int width,
  required int height,
}) {}
