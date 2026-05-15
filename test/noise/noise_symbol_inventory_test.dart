import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _NoiseNewNative =
    ffi.Pointer<bindings.TCOD_Noise> Function(
      ffi.Int,
      ffi.Float,
      ffi.Float,
      ffi.Pointer<bindings.TCOD_Random>,
    );
typedef _NoiseDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Noise>);
typedef _NoiseSetTypeNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Noise>, ffi.UnsignedInt);
typedef _NoiseGetNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_Noise>,
      ffi.Pointer<ffi.Float>,
    );
typedef _NoiseGetExNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_Noise>,
      ffi.Pointer<ffi.Float>,
      ffi.UnsignedInt,
    );
typedef _NoiseGetOctavesNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_Noise>,
      ffi.Pointer<ffi.Float>,
      ffi.Float,
    );
typedef _NoiseGetOctavesExNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_Noise>,
      ffi.Pointer<ffi.Float>,
      ffi.Float,
      ffi.UnsignedInt,
    );
typedef _NoiseVectorizedNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Noise>,
      ffi.UnsignedInt,
      ffi.Int,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
    );
typedef _NoiseVectorizedOctavesNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Noise>,
      ffi.UnsignedInt,
      ffi.Float,
      ffi.Int,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
    );

void main() {
  group('P13-01 noise symbol inventory', () {
    test('keeps the selected scalar and vectorized noise subset available', () {
      final lookedUpSymbols = <String>[];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(
        <T extends ffi.NativeType>(String symbolName) {
          lookedUpSymbols.add(symbolName);

          return switch (symbolName) {
            'TCOD_noise_new' => ffi.Pointer.fromFunction<_NoiseNewNative>(
              _fakeNoiseNew,
            ).cast<T>(),
            'TCOD_noise_set_type' =>
              ffi.Pointer.fromFunction<_NoiseSetTypeNative>(
                _fakeNoiseSetType,
              ).cast<T>(),
            'TCOD_noise_get' => ffi.Pointer.fromFunction<_NoiseGetNative>(
              _fakeNoiseGet,
              0.0,
            ).cast<T>(),
            'TCOD_noise_get_ex' => ffi.Pointer.fromFunction<_NoiseGetExNative>(
              _fakeNoiseGetEx,
              0.0,
            ).cast<T>(),
            'TCOD_noise_get_fbm' =>
              ffi.Pointer.fromFunction<_NoiseGetOctavesNative>(
                _fakeNoiseGetFbm,
                0.0,
              ).cast<T>(),
            'TCOD_noise_get_fbm_ex' =>
              ffi.Pointer.fromFunction<_NoiseGetOctavesExNative>(
                _fakeNoiseGetFbmEx,
                0.0,
              ).cast<T>(),
            'TCOD_noise_get_turbulence' =>
              ffi.Pointer.fromFunction<_NoiseGetOctavesNative>(
                _fakeNoiseGetTurbulence,
                0.0,
              ).cast<T>(),
            'TCOD_noise_get_turbulence_ex' =>
              ffi.Pointer.fromFunction<_NoiseGetOctavesExNative>(
                _fakeNoiseGetTurbulenceEx,
                0.0,
              ).cast<T>(),
            'TCOD_noise_get_vectorized' =>
              ffi.Pointer.fromFunction<_NoiseVectorizedNative>(
                _fakeNoiseGetVectorized,
              ).cast<T>(),
            'TCOD_noise_get_fbm_vectorized' =>
              ffi.Pointer.fromFunction<_NoiseVectorizedOctavesNative>(
                _fakeNoiseGetFbmVectorized,
              ).cast<T>(),
            'TCOD_noise_get_turbulence_vectorized' =>
              ffi.Pointer.fromFunction<_NoiseVectorizedOctavesNative>(
                _fakeNoiseGetTurbulenceVectorized,
              ).cast<T>(),
            'TCOD_noise_delete' => ffi.Pointer.fromFunction<_NoiseDeleteNative>(
              _fakeNoiseDelete,
            ).cast<T>(),
            _ => throw UnsupportedError(
              'Unexpected symbol lookup: $symbolName',
            ),
          };
        },
      );

      final point = pkg_ffi.calloc<ffi.Float>(2);
      final out = pkg_ffi.calloc<ffi.Float>(2);
      try {
        final noise = bindingsLibrary.TCOD_noise_new(2, 0.5, 2, ffi.nullptr);
        bindingsLibrary.TCOD_noise_set_type(
          noise,
          bindings.TCOD_noise_type_t.TCOD_NOISE_SIMPLEX,
        );
        expect(bindingsLibrary.TCOD_noise_get(noise, point), 0.25);
        expect(
          bindingsLibrary.TCOD_noise_get_ex(
            noise,
            point,
            bindings.TCOD_noise_type_t.TCOD_NOISE_PERLIN,
          ),
          0.5,
        );
        expect(bindingsLibrary.TCOD_noise_get_fbm(noise, point, 4), 0.75);
        expect(
          bindingsLibrary.TCOD_noise_get_fbm_ex(
            noise,
            point,
            4,
            bindings.TCOD_noise_type_t.TCOD_NOISE_WAVELET,
          ),
          1,
        );
        expect(
          bindingsLibrary.TCOD_noise_get_turbulence(noise, point, 4),
          1.25,
        );
        expect(
          bindingsLibrary.TCOD_noise_get_turbulence_ex(
            noise,
            point,
            4,
            bindings.TCOD_noise_type_t.TCOD_NOISE_SIMPLEX,
          ),
          1.5,
        );
        bindingsLibrary.TCOD_noise_get_vectorized(
          noise,
          bindings.TCOD_noise_type_t.TCOD_NOISE_SIMPLEX,
          2,
          point,
          point,
          ffi.nullptr,
          ffi.nullptr,
          out,
        );
        expect(out[0], 1.75);
        bindingsLibrary.TCOD_noise_get_fbm_vectorized(
          noise,
          bindings.TCOD_noise_type_t.TCOD_NOISE_SIMPLEX,
          4,
          2,
          point,
          point,
          ffi.nullptr,
          ffi.nullptr,
          out,
        );
        expect(out[0], 2);
        bindingsLibrary.TCOD_noise_get_turbulence_vectorized(
          noise,
          bindings.TCOD_noise_type_t.TCOD_NOISE_SIMPLEX,
          4,
          2,
          point,
          point,
          ffi.nullptr,
          ffi.nullptr,
          out,
        );
        expect(out[0], 2.25);
        bindingsLibrary.TCOD_noise_delete(noise);
      } finally {
        pkg_ffi.calloc.free(out);
        pkg_ffi.calloc.free(point);
      }

      expect(
        lookedUpSymbols,
        equals(<String>[
          'TCOD_noise_new',
          'TCOD_noise_set_type',
          'TCOD_noise_get',
          'TCOD_noise_get_ex',
          'TCOD_noise_get_fbm',
          'TCOD_noise_get_fbm_ex',
          'TCOD_noise_get_turbulence',
          'TCOD_noise_get_turbulence_ex',
          'TCOD_noise_get_vectorized',
          'TCOD_noise_get_fbm_vectorized',
          'TCOD_noise_get_turbulence_vectorized',
          'TCOD_noise_delete',
        ]),
      );
    });
  });
}

ffi.Pointer<bindings.TCOD_Noise> _fakeNoiseNew(
  int dimensions,
  double hurst,
  double lacunarity,
  ffi.Pointer<bindings.TCOD_Random> random,
) {
  return ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xA01);
}

void _fakeNoiseDelete(ffi.Pointer<bindings.TCOD_Noise> noise) {}

void _fakeNoiseSetType(ffi.Pointer<bindings.TCOD_Noise> noise, int type) {}

double _fakeNoiseGet(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
) {
  return 0.25;
}

double _fakeNoiseGetEx(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  int type,
) {
  return 0.5;
}

double _fakeNoiseGetFbm(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
) {
  return 0.75;
}

double _fakeNoiseGetFbmEx(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
  int type,
) {
  return 1;
}

double _fakeNoiseGetTurbulence(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
) {
  return 1.25;
}

double _fakeNoiseGetTurbulenceEx(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
  int type,
) {
  return 1.5;
}

void _fakeNoiseGetVectorized(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  int type,
  int sampleCount,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Float> z,
  ffi.Pointer<ffi.Float> w,
  ffi.Pointer<ffi.Float> out,
) {
  out[0] = 1.75;
}

void _fakeNoiseGetFbmVectorized(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  int type,
  double octaves,
  int sampleCount,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Float> z,
  ffi.Pointer<ffi.Float> w,
  ffi.Pointer<ffi.Float> out,
) {
  out[0] = 2;
}

void _fakeNoiseGetTurbulenceVectorized(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  int type,
  double octaves,
  int sampleCount,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Float> z,
  ffi.Pointer<ffi.Float> w,
  ffi.Pointer<ffi.Float> out,
) {
  out[0] = 2.25;
}
