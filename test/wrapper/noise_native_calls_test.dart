import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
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
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Noise> _createdNoisePointer = ffi.nullptr;
({int dimensions, double hurst, double lacunarity, int randomAddress})?
_capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Noise>? _deletedNoise;
({int address, int type})? _capturedSetTypeArgs;
({String symbol, int address, List<double> point, double? octaves, int? type})?
_capturedSampleArgs;
({
  String symbol,
  int address,
  int type,
  double? octaves,
  int sampleCount,
  List<double> x,
  List<double> y,
  int zAddress,
  int wAddress,
})?
_capturedVectorizedArgs;
int _pointReadLength = 0;
double _nextSampleResult = 0;
String? _nextNoiseErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodNoiseNativeCalls', () {
    test('createNoise routes to TCOD_noise_new', () {
      _createdNoisePointer = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(
        0xC01,
      );
      final calls = TcodNoiseNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xB01,
      );

      final noise = calls.createNoise(
        dimensions: 3,
        hurst: 0.75,
        lacunarity: 2.5,
        random: randomPointer,
      );

      expect(noise.address, 0xC01);
      expect(_capturedCreateArgs, (
        dimensions: 3,
        hurst: 0.75,
        lacunarity: 2.5,
        randomAddress: 0xB01,
      ));
    });

    test('createNoise converts null allocation into native exception', () {
      _nextNoiseErrorMessage = 'allocation failed';
      final calls = TcodNoiseNativeCalls(_fakeBindings);

      expect(
        () => calls.createNoise(
          dimensions: 2,
          hurst: 0.5,
          lacunarity: 2,
          random: ffi.nullptr,
        ),
        throwsA(isA<TcodNativeException>()),
      );
    });

    test('deleteNoise routes to TCOD_noise_delete', () {
      final calls = TcodNoiseNativeCalls(_fakeBindings);
      final noisePointer = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC02);

      calls.deleteNoise(noisePointer);

      expect(_deletedNoise?.address, 0xC02);
    });

    test('setType routes to TCOD_noise_set_type', () {
      final calls = TcodNoiseNativeCalls(_fakeBindings);
      final noisePointer = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC03);

      calls.setType(noisePointer, TcodNoiseAlgorithm.wavelet);

      expect(_capturedSetTypeArgs, (address: 0xC03, type: 4));
    });

    test('sampling methods marshal points and parameters', () {
      _nextSampleResult = 1.25;
      final calls = TcodNoiseNativeCalls(_fakeBindings);
      final noisePointer = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC04);

      _pointReadLength = 2;
      expect(calls.get(noisePointer, <double>[1, 2]), 1.25);
      _expectCapturedSample(
        symbol: 'TCOD_noise_get',
        address: 0xC04,
        point: <double>[1, 2],
      );

      expect(
        calls.getEx(noisePointer, <double>[3, 4], TcodNoiseAlgorithm.perlin),
        1.25,
      );
      _expectCapturedSample(
        symbol: 'TCOD_noise_get_ex',
        address: 0xC04,
        point: <double>[3, 4],
        type: 1,
      );

      expect(calls.getFbm(noisePointer, <double>[5, 6], 3), 1.25);
      _expectCapturedSample(
        symbol: 'TCOD_noise_get_fbm',
        address: 0xC04,
        point: <double>[5, 6],
        octaves: 3,
      );

      expect(
        calls.getFbmEx(
          noisePointer,
          <double>[7, 8],
          4,
          TcodNoiseAlgorithm.simplex,
        ),
        1.25,
      );
      _expectCapturedSample(
        symbol: 'TCOD_noise_get_fbm_ex',
        address: 0xC04,
        point: <double>[7, 8],
        octaves: 4,
        type: 2,
      );

      expect(calls.getTurbulence(noisePointer, <double>[9, 10], 5), 1.25);
      _expectCapturedSample(
        symbol: 'TCOD_noise_get_turbulence',
        address: 0xC04,
        point: <double>[9, 10],
        octaves: 5,
      );

      expect(
        calls.getTurbulenceEx(
          noisePointer,
          <double>[11, 12],
          6,
          TcodNoiseAlgorithm.wavelet,
        ),
        1.25,
      );
      _expectCapturedSample(
        symbol: 'TCOD_noise_get_turbulence_ex',
        address: 0xC04,
        point: <double>[11, 12],
        octaves: 6,
        type: 4,
      );
    });

    test('vectorized 2D methods marshal coordinates and output arrays', () {
      final calls = TcodNoiseNativeCalls(_fakeBindings);
      final noisePointer = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC08);

      expect(
        calls.getVectorized2D(
          noisePointer,
          width: 2,
          height: 3,
          originX: 10,
          originY: 20,
          stepX: 0.5,
          stepY: 2,
          algorithm: TcodNoiseAlgorithm.perlin,
        ),
        <double>[30, 32, 34, 30.5, 32.5, 34.5],
      );
      _expectCapturedVectorized(
        symbol: 'TCOD_noise_get_vectorized',
        address: 0xC08,
        type: 1,
        sampleCount: 6,
        x: <double>[10, 10, 10, 10.5, 10.5, 10.5],
        y: <double>[20, 22, 24, 20, 22, 24],
      );

      expect(
        calls.getFbmVectorized2D(
          noisePointer,
          width: 1,
          height: 2,
          originX: 1,
          originY: 2,
          stepX: 3,
          stepY: 4,
          octaves: 5,
          algorithm: TcodNoiseAlgorithm.simplex,
        ),
        <double>[8, 12],
      );
      _expectCapturedVectorized(
        symbol: 'TCOD_noise_get_fbm_vectorized',
        address: 0xC08,
        type: 2,
        octaves: 5,
        sampleCount: 2,
        x: <double>[1, 1],
        y: <double>[2, 6],
      );

      expect(
        calls.getTurbulenceVectorized2D(
          noisePointer,
          width: 1,
          height: 1,
          originX: -2,
          originY: 0.5,
          stepX: 1,
          stepY: 1,
          octaves: 3,
          algorithm: TcodNoiseAlgorithm.wavelet,
        ),
        <double>[1.5],
      );
      _expectCapturedVectorized(
        symbol: 'TCOD_noise_get_turbulence_vectorized',
        address: 0xC08,
        type: 4,
        octaves: 3,
        sampleCount: 1,
        x: <double>[-2],
        y: <double>[0.5],
      );
    });

    test('guards null pointers and invalid point input', () {
      final calls = TcodNoiseNativeCalls(_fakeBindings);
      final noisePointer = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC05);

      expect(() => calls.deleteNoise(ffi.nullptr), throwsArgumentError);
      expect(
        () => calls.setType(ffi.nullptr, TcodNoiseAlgorithm.perlin),
        throwsArgumentError,
      );
      expect(() => calls.get(ffi.nullptr, <double>[0]), throwsArgumentError);
      expect(() => calls.get(noisePointer, <double>[]), throwsRangeError);
      expect(
        () => calls.get(noisePointer, <double>[0, 1, 2, 3, 4]),
        throwsRangeError,
      );
      expect(
        () => calls.get(noisePointer, <double>[double.infinity]),
        throwsArgumentError,
      );
      expect(
        () => calls.getFbm(noisePointer, <double>[0], 0),
        throwsRangeError,
      );
      expect(
        () => calls.getVectorized2D(
          ffi.nullptr,
          width: 1,
          height: 1,
          originX: 0,
          originY: 0,
          stepX: 1,
          stepY: 1,
          algorithm: TcodNoiseAlgorithm.simplex,
        ),
        throwsArgumentError,
      );
      expect(
        () => calls.getVectorized2D(
          noisePointer,
          width: 0,
          height: 1,
          originX: 0,
          originY: 0,
          stepX: 1,
          stepY: 1,
          algorithm: TcodNoiseAlgorithm.simplex,
        ),
        throwsRangeError,
      );
      expect(
        () => calls.getVectorized2D(
          noisePointer,
          width: 1,
          height: 1,
          originX: double.nan,
          originY: 0,
          stepX: 1,
          stepY: 1,
          algorithm: TcodNoiseAlgorithm.simplex,
        ),
        throwsArgumentError,
      );
      expect(
        () => calls.getFbmVectorized2D(
          noisePointer,
          width: 1,
          height: 1,
          originX: 0,
          originY: 0,
          stepX: 1,
          stepY: 1,
          octaves: 0,
          algorithm: TcodNoiseAlgorithm.simplex,
        ),
        throwsRangeError,
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_noise_new' => ffi.Pointer.fromFunction<_NoiseNewNative>(
      _fakeNoiseNew,
    ).cast<T>(),
    'TCOD_noise_delete' => ffi.Pointer.fromFunction<_NoiseDeleteNative>(
      _fakeNoiseDelete,
    ).cast<T>(),
    'TCOD_noise_set_type' => ffi.Pointer.fromFunction<_NoiseSetTypeNative>(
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
    'TCOD_noise_get_fbm' => ffi.Pointer.fromFunction<_NoiseGetOctavesNative>(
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
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<bindings.TCOD_Noise> _fakeNoiseNew(
  int dimensions,
  double hurst,
  double lacunarity,
  ffi.Pointer<bindings.TCOD_Random> random,
) {
  _capturedCreateArgs = (
    dimensions: dimensions,
    hurst: hurst,
    lacunarity: lacunarity,
    randomAddress: random.address,
  );
  if (_nextNoiseErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdNoisePointer;
}

void _fakeNoiseDelete(ffi.Pointer<bindings.TCOD_Noise> noise) {
  _deletedNoise = noise;
}

void _fakeNoiseSetType(ffi.Pointer<bindings.TCOD_Noise> noise, int type) {
  _capturedSetTypeArgs = (address: noise.address, type: type);
}

double _fakeNoiseGet(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
) {
  _captureSample('TCOD_noise_get', noise, point);
  return _nextSampleResult;
}

double _fakeNoiseGetEx(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  int type,
) {
  _captureSample('TCOD_noise_get_ex', noise, point, type: type);
  return _nextSampleResult;
}

double _fakeNoiseGetFbm(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
) {
  _captureSample('TCOD_noise_get_fbm', noise, point, octaves: octaves);
  return _nextSampleResult;
}

double _fakeNoiseGetFbmEx(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
  int type,
) {
  _captureSample(
    'TCOD_noise_get_fbm_ex',
    noise,
    point,
    octaves: octaves,
    type: type,
  );
  return _nextSampleResult;
}

double _fakeNoiseGetTurbulence(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
) {
  _captureSample('TCOD_noise_get_turbulence', noise, point, octaves: octaves);
  return _nextSampleResult;
}

double _fakeNoiseGetTurbulenceEx(
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point,
  double octaves,
  int type,
) {
  _captureSample(
    'TCOD_noise_get_turbulence_ex',
    noise,
    point,
    octaves: octaves,
    type: type,
  );
  return _nextSampleResult;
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
  _captureVectorized(
    'TCOD_noise_get_vectorized',
    noise,
    type,
    null,
    sampleCount,
    x,
    y,
    z,
    w,
  );
  _writeVectorizedOutput(sampleCount, x, y, out);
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
  _captureVectorized(
    'TCOD_noise_get_fbm_vectorized',
    noise,
    type,
    octaves,
    sampleCount,
    x,
    y,
    z,
    w,
  );
  _writeVectorizedOutput(sampleCount, x, y, out, offset: octaves);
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
  _captureVectorized(
    'TCOD_noise_get_turbulence_vectorized',
    noise,
    type,
    octaves,
    sampleCount,
    x,
    y,
    z,
    w,
  );
  _writeVectorizedOutput(sampleCount, x, y, out, offset: octaves);
}

void _captureSample(
  String symbol,
  ffi.Pointer<bindings.TCOD_Noise> noise,
  ffi.Pointer<ffi.Float> point, {
  double? octaves,
  int? type,
}) {
  _capturedSampleArgs = (
    symbol: symbol,
    address: noise.address,
    point: List<double>.generate(_pointReadLength, (index) => point[index]),
    octaves: octaves,
    type: type,
  );
}

void _captureVectorized(
  String symbol,
  ffi.Pointer<bindings.TCOD_Noise> noise,
  int type,
  double? octaves,
  int sampleCount,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Float> z,
  ffi.Pointer<ffi.Float> w,
) {
  _capturedVectorizedArgs = (
    symbol: symbol,
    address: noise.address,
    type: type,
    octaves: octaves,
    sampleCount: sampleCount,
    x: List<double>.generate(sampleCount, (index) => x[index]),
    y: List<double>.generate(sampleCount, (index) => y[index]),
    zAddress: z.address,
    wAddress: w.address,
  );
}

void _writeVectorizedOutput(
  int sampleCount,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Float> out, {
  double offset = 0,
}) {
  for (var index = 0; index < sampleCount; index += 1) {
    out[index] = x[index] + y[index] + offset;
  }
}

void _expectCapturedSample({
  required String symbol,
  required int address,
  required List<double> point,
  double? octaves,
  int? type,
}) {
  final args = _capturedSampleArgs;
  expect(args, isNotNull);
  expect(args!.symbol, symbol);
  expect(args.address, address);
  expect(args.point, point);
  expect(args.octaves, octaves);
  expect(args.type, type);
}

void _expectCapturedVectorized({
  required String symbol,
  required int address,
  required int type,
  double? octaves,
  required int sampleCount,
  required List<double> x,
  required List<double> y,
}) {
  final args = _capturedVectorizedArgs;
  expect(args, isNotNull);
  expect(args!.symbol, symbol);
  expect(args.address, address);
  expect(args.type, type);
  expect(args.octaves, octaves);
  expect(args.sampleCount, sampleCount);
  expect(args.x, x);
  expect(args.y, y);
  expect(args.zAddress, 0);
  expect(args.wAddress, 0);
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer);
    _fakeErrorPointer = ffi.nullptr;
  }
}

void _setFakeErrorMessage(String message) {
  _fakeErrorPointer = message.toNativeUtf8().cast<ffi.Char>();
}

void _resetFakeState() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer);
  }
  _fakeErrorPointer = ffi.nullptr;
  _createdNoisePointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedNoise = null;
  _capturedSetTypeArgs = null;
  _capturedSampleArgs = null;
  _capturedVectorizedArgs = null;
  _pointReadLength = 0;
  _nextSampleResult = 0;
  _nextNoiseErrorMessage = null;
}
