import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../noise/src/tcod_noise.dart';
import '../../random/src/tcod_random.dart';
import '../../wrapper/src/heightmap_native_calls.dart';
import '../../wrapper/src/owned_native_resource.dart';
import 'tcod_heightmap_validation.dart';

typedef CreateNativeHeightmapCallback =
    ffi.Pointer<bindings.TCOD_heightmap_t> Function({
      required int width,
      required int height,
    });
typedef DeleteNativeHeightmapCallback =
    void Function(ffi.Pointer<bindings.TCOD_heightmap_t> nativeHeightmap);
typedef HeightmapCellQueryCallback = double Function(int x, int y);
typedef HeightmapInterpolatedQueryCallback =
    double Function(double x, double y);
typedef HeightmapSetValueCallback = void Function(int x, int y, double value);
typedef HeightmapNormalCallback =
    ({double x, double y, double z}) Function(
      double x,
      double y, {
      required double waterLevel,
    });
typedef HeightmapMinMaxCallback = ({double min, double max}) Function();
typedef HeightmapCountCellsCallback =
    int Function({required double min, required double max});
typedef HeightmapHasLandOnBorderCallback =
    bool Function({required double waterLevel});
typedef HeightmapVoidCallback = void Function();
typedef HeightmapValueCallback = void Function(double value);
typedef HeightmapRangeCallback =
    void Function({required double min, required double max});
typedef HeightmapCopyCallback =
    void Function(ffi.Pointer<bindings.TCOD_heightmap_t> source);
typedef HeightmapCombineCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t> other,
      ffi.Pointer<bindings.TCOD_heightmap_t> output,
    );
typedef HeightmapLerpCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t> other,
      ffi.Pointer<bindings.TCOD_heightmap_t> output, {
      required double coefficient,
    });
typedef HeightmapHillCallback =
    void Function({
      required double x,
      required double y,
      required double radius,
      required double height,
    });
typedef HeightmapDigBezierCallback =
    void Function(
      List<({int x, int y})> points, {
      required double startRadius,
      required double startDepth,
      required double endRadius,
      required double endDepth,
    });
typedef HeightmapRainErosionCallback =
    void Function({
      required int dropCount,
      required double erosionCoefficient,
      required double sedimentationCoefficient,
      required ffi.Pointer<bindings.TCOD_Random> random,
    });
typedef HeightmapKernelTransformCallback =
    void Function(
      List<({int dx, int dy, double weight})> kernel, {
      required double minLevel,
      required double maxLevel,
    });
typedef HeightmapAddVoronoiCallback =
    void Function({
      required int pointCount,
      required List<double> coefficients,
      required ffi.Pointer<bindings.TCOD_Random> random,
    });
typedef HeightmapMidPointDisplacementCallback =
    void Function({
      required ffi.Pointer<bindings.TCOD_Random> random,
      required double roughness,
    });
typedef HeightmapFbmCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Noise> noise, {
      required double mulX,
      required double mulY,
      required double addX,
      required double addY,
      required double octaves,
      required double delta,
      required double scale,
    });

/// Safe owner for a native libtcod heightmap.
final class TcodHeightmap extends OwnedNativeResource {
  TcodHeightmap._(
    this.width,
    this.height,
    this._nativeHeightmap,
    this._deleteNativeHeightmap,
    this._getValue,
    this._getInterpolatedValue,
    this._setValue,
    this._getSlope,
    this._getNormal,
    this._getMinMax,
    this._countCells,
    this._hasLandOnBorder,
    this._clear,
    this._add,
    this._scale,
    this._clamp,
    this._normalize,
    this._copyFrom,
    this._addHeightmap,
    this._multiplyHeightmap,
    this._lerpHeightmap,
    this._addHill,
    this._digHill,
    this._digBezier,
    this._rainErosion,
    this._kernelTransform,
    this._addVoronoi,
    this._midPointDisplacement,
    this._addFbm,
    this._scaleFbm,
  );

  /// Create an owned heightmap with the given [width] and [height].
  factory TcodHeightmap.create({required int width, required int height}) {
    final nativeCalls = TcodHeightmapNativeCalls.forDefaultRuntime();
    return _createTcodHeightmap(
      nativeCalls: nativeCalls,
      width: width,
      height: height,
      createNativeHeightmap: nativeCalls.createHeightmap,
      deleteNativeHeightmap: nativeCalls.deleteHeightmap,
    );
  }

  /// The number of heightmap columns.
  final int width;

  /// The number of heightmap rows.
  final int height;

  ffi.Pointer<bindings.TCOD_heightmap_t> _nativeHeightmap;
  final DeleteNativeHeightmapCallback _deleteNativeHeightmap;
  final HeightmapCellQueryCallback _getValue;
  final HeightmapInterpolatedQueryCallback _getInterpolatedValue;
  final HeightmapSetValueCallback _setValue;
  final HeightmapCellQueryCallback _getSlope;
  final HeightmapNormalCallback _getNormal;
  final HeightmapMinMaxCallback _getMinMax;
  final HeightmapCountCellsCallback _countCells;
  final HeightmapHasLandOnBorderCallback _hasLandOnBorder;
  final HeightmapVoidCallback _clear;
  final HeightmapValueCallback _add;
  final HeightmapValueCallback _scale;
  final HeightmapRangeCallback _clamp;
  final HeightmapRangeCallback _normalize;
  final HeightmapCopyCallback _copyFrom;
  final HeightmapCombineCallback _addHeightmap;
  final HeightmapCombineCallback _multiplyHeightmap;
  final HeightmapLerpCallback _lerpHeightmap;
  final HeightmapHillCallback _addHill;
  final HeightmapHillCallback _digHill;
  final HeightmapDigBezierCallback _digBezier;
  final HeightmapRainErosionCallback _rainErosion;
  final HeightmapKernelTransformCallback _kernelTransform;
  final HeightmapAddVoronoiCallback _addVoronoi;
  final HeightmapMidPointDisplacementCallback _midPointDisplacement;
  final HeightmapFbmCallback _addFbm;
  final HeightmapFbmCallback _scaleFbm;

  /// Total number of heightmap cells.
  int get cellCount => width * height;

  /// Return the value at [x], [y].
  double getValue(int x, int y) {
    ensureNotDisposed('getValue');
    _requireCoordinates(x, y);
    return _getValue(x, y);
  }

  /// Set the value at [x], [y].
  void setValue(int x, int y, double value) {
    ensureNotDisposed('setValue');
    _requireCoordinates(x, y);
    requireFiniteTcodHeightmapValue(value, 'value');
    _setValue(x, y, value);
  }

  /// Return an interpolated value from fractional heightmap coordinates.
  double getInterpolatedValue(double x, double y) {
    ensureNotDisposed('getInterpolatedValue');
    requireFiniteTcodHeightmapValue(x, 'x');
    requireFiniteTcodHeightmapValue(y, 'y');
    return _getInterpolatedValue(x, y);
  }

  /// Return the slope at [x], [y].
  double getSlope(int x, int y) {
    ensureNotDisposed('getSlope');
    _requireCoordinates(x, y);
    return _getSlope(x, y);
  }

  /// Return a normal vector at fractional heightmap coordinates.
  ({double x, double y, double z}) getNormal(
    double x,
    double y, {
    double waterLevel = 0,
  }) {
    ensureNotDisposed('getNormal');
    requireFiniteTcodHeightmapValue(x, 'x');
    requireFiniteTcodHeightmapValue(y, 'y');
    requireFiniteTcodHeightmapValue(waterLevel, 'waterLevel');
    return _getNormal(x, y, waterLevel: waterLevel);
  }

  /// Return the minimum and maximum values currently in this heightmap.
  ({double min, double max}) getMinMax() {
    ensureNotDisposed('getMinMax');
    return _getMinMax();
  }

  /// Count cells with values between [min] and [max].
  int countCells({required double min, required double max}) {
    ensureNotDisposed('countCells');
    requireValidTcodHeightmapRange(min: min, max: max);
    return _countCells(min: min, max: max);
  }

  /// Return whether any border cell is above [waterLevel].
  bool hasLandOnBorder({double waterLevel = 0}) {
    ensureNotDisposed('hasLandOnBorder');
    requireFiniteTcodHeightmapValue(waterLevel, 'waterLevel');
    return _hasLandOnBorder(waterLevel: waterLevel);
  }

  /// Clear all heightmap values.
  void clear() {
    ensureNotDisposed('clear');
    _clear();
  }

  /// Add [value] to all cells.
  void add(double value) {
    ensureNotDisposed('add');
    requireFiniteTcodHeightmapValue(value, 'value');
    _add(value);
  }

  /// Scale all cells by [value].
  void scale(double value) {
    ensureNotDisposed('scale');
    requireFiniteTcodHeightmapValue(value, 'value');
    _scale(value);
  }

  /// Clamp all cells into the `[min, max]` range.
  void clamp({required double min, required double max}) {
    ensureNotDisposed('clamp');
    requireValidTcodHeightmapRange(min: min, max: max);
    _clamp(min: min, max: max);
  }

  /// Normalize all cells into the `[min, max]` range.
  void normalize({double min = 0, double max = 1}) {
    ensureNotDisposed('normalize');
    requireValidTcodHeightmapRange(min: min, max: max);
    _normalize(min: min, max: max);
  }

  /// Copy values from [source] into this heightmap.
  void copyFrom(TcodHeightmap source) {
    ensureNotDisposed('copyFrom');
    final sourceNative = nativeHeightmapHandleForOperation(
      source,
      operation: 'copyFrom source',
    );
    _requireSameSize(source, 'copyFrom source');
    _copyFrom(sourceNative);
  }

  /// Add this heightmap and [other], writing the result to [output].
  void addHeightmap(TcodHeightmap other, {required TcodHeightmap output}) {
    ensureNotDisposed('addHeightmap');
    final otherNative = nativeHeightmapHandleForOperation(
      other,
      operation: 'addHeightmap other',
    );
    final outputNative = nativeHeightmapHandleForOperation(
      output,
      operation: 'addHeightmap output',
    );
    _requireSameSize(other, 'addHeightmap other');
    _requireSameSize(output, 'addHeightmap output');
    _addHeightmap(otherNative, outputNative);
  }

  /// Multiply this heightmap and [other], writing the result to [output].
  void multiplyHeightmap(TcodHeightmap other, {required TcodHeightmap output}) {
    ensureNotDisposed('multiplyHeightmap');
    final otherNative = nativeHeightmapHandleForOperation(
      other,
      operation: 'multiplyHeightmap other',
    );
    final outputNative = nativeHeightmapHandleForOperation(
      output,
      operation: 'multiplyHeightmap output',
    );
    _requireSameSize(other, 'multiplyHeightmap other');
    _requireSameSize(output, 'multiplyHeightmap output');
    _multiplyHeightmap(otherNative, outputNative);
  }

  /// Interpolate this heightmap and [other], writing the result to [output].
  void lerpHeightmap(
    TcodHeightmap other, {
    required TcodHeightmap output,
    required double coefficient,
  }) {
    ensureNotDisposed('lerpHeightmap');
    final otherNative = nativeHeightmapHandleForOperation(
      other,
      operation: 'lerpHeightmap other',
    );
    final outputNative = nativeHeightmapHandleForOperation(
      output,
      operation: 'lerpHeightmap output',
    );
    _requireSameSize(other, 'lerpHeightmap other');
    _requireSameSize(output, 'lerpHeightmap output');
    requireFiniteTcodHeightmapValue(coefficient, 'coefficient');
    _lerpHeightmap(otherNative, outputNative, coefficient: coefficient);
  }

  /// Add a hill to this heightmap.
  void addHill({
    required double x,
    required double y,
    required double radius,
    required double height,
  }) {
    ensureNotDisposed('addHill');
    _requireHillArgs(x: x, y: y, radius: radius, height: height);
    _addHill(x: x, y: y, radius: radius, height: height);
  }

  /// Dig a hill into this heightmap.
  void digHill({
    required double x,
    required double y,
    required double radius,
    required double height,
  }) {
    ensureNotDisposed('digHill');
    _requireHillArgs(x: x, y: y, radius: radius, height: height);
    _digHill(x: x, y: y, radius: radius, height: height);
  }

  /// Dig a Bezier path into this heightmap using exactly four control points.
  void digBezier(
    List<({int x, int y})> points, {
    required double startRadius,
    required double startDepth,
    required double endRadius,
    required double endDepth,
  }) {
    ensureNotDisposed('digBezier');
    requireExactTcodHeightmapPointCount(
      points.length,
      expected: 4,
      name: 'points',
    );
    requirePositiveFiniteTcodHeightmapValue(startRadius, 'startRadius');
    requireFiniteTcodHeightmapValue(startDepth, 'startDepth');
    requirePositiveFiniteTcodHeightmapValue(endRadius, 'endRadius');
    requireFiniteTcodHeightmapValue(endDepth, 'endDepth');
    _digBezier(
      points,
      startRadius: startRadius,
      startDepth: startDepth,
      endRadius: endRadius,
      endDepth: endDepth,
    );
  }

  /// Simulate rain erosion.
  void rainErosion({
    required int dropCount,
    required double erosionCoefficient,
    required double sedimentationCoefficient,
    TcodRandom? random,
  }) {
    ensureNotDisposed('rainErosion');
    requireNonNegativeTcodHeightmapCount(dropCount, 'dropCount');
    requireFiniteTcodHeightmapValue(erosionCoefficient, 'erosionCoefficient');
    requireFiniteTcodHeightmapValue(
      sedimentationCoefficient,
      'sedimentationCoefficient',
    );
    _rainErosion(
      dropCount: dropCount,
      erosionCoefficient: erosionCoefficient,
      sedimentationCoefficient: sedimentationCoefficient,
      random: _nativeRandom(random, 'rainErosion random'),
    );
  }

  /// Apply a custom kernel transform.
  void kernelTransform(
    List<({int dx, int dy, double weight})> kernel, {
    required double minLevel,
    required double maxLevel,
  }) {
    ensureNotDisposed('kernelTransform');
    requirePositiveTcodHeightmapCount(kernel.length, 'kernel.length');
    requireValidTcodHeightmapRange(min: minLevel, max: maxLevel);
    for (var index = 0; index < kernel.length; index += 1) {
      requireFiniteTcodHeightmapValue(
        kernel[index].weight,
        'kernel[$index].weight',
      );
    }
    _kernelTransform(kernel, minLevel: minLevel, maxLevel: maxLevel);
  }

  /// Add a Voronoi diagram to this heightmap.
  void addVoronoi({
    required int pointCount,
    required List<double> coefficients,
    TcodRandom? random,
  }) {
    ensureNotDisposed('addVoronoi');
    requirePositiveTcodHeightmapCount(pointCount, 'pointCount');
    requirePositiveTcodHeightmapCount(
      coefficients.length,
      'coefficients.length',
    );
    for (var index = 0; index < coefficients.length; index += 1) {
      requireFiniteTcodHeightmapValue(
        coefficients[index],
        'coefficients[$index]',
      );
    }
    _addVoronoi(
      pointCount: pointCount,
      coefficients: coefficients,
      random: _nativeRandom(random, 'addVoronoi random'),
    );
  }

  /// Apply midpoint displacement to this heightmap.
  void midPointDisplacement({TcodRandom? random, required double roughness}) {
    ensureNotDisposed('midPointDisplacement');
    requireFiniteTcodHeightmapValue(roughness, 'roughness');
    _midPointDisplacement(
      random: _nativeRandom(random, 'midPointDisplacement random'),
      roughness: roughness,
    );
  }

  /// Add fBm noise to this heightmap.
  void addFbm(
    TcodNoise noise, {
    double mulX = 1,
    double mulY = 1,
    double addX = 0,
    double addY = 0,
    double octaves = 4,
    double delta = 0,
    double scale = 1,
  }) {
    ensureNotDisposed('addFbm');
    _requireFbmArgs(
      mulX: mulX,
      mulY: mulY,
      addX: addX,
      addY: addY,
      octaves: octaves,
      delta: delta,
      scale: scale,
    );
    _addFbm(
      nativeNoiseHandleForOperation(noise, operation: 'addFbm noise'),
      mulX: mulX,
      mulY: mulY,
      addX: addX,
      addY: addY,
      octaves: octaves,
      delta: delta,
      scale: scale,
    );
  }

  /// Scale this heightmap by fBm noise.
  void scaleFbm(
    TcodNoise noise, {
    double mulX = 1,
    double mulY = 1,
    double addX = 0,
    double addY = 0,
    double octaves = 4,
    double delta = 0,
    double scale = 1,
  }) {
    ensureNotDisposed('scaleFbm');
    _requireFbmArgs(
      mulX: mulX,
      mulY: mulY,
      addX: addX,
      addY: addY,
      octaves: octaves,
      delta: delta,
      scale: scale,
    );
    _scaleFbm(
      nativeNoiseHandleForOperation(noise, operation: 'scaleFbm noise'),
      mulX: mulX,
      mulY: mulY,
      addX: addX,
      addY: addY,
      octaves: octaves,
      delta: delta,
      scale: scale,
    );
  }

  @override
  void disposeResource() {
    final nativeHeightmap = _nativeHeightmap;
    _nativeHeightmap = ffi.nullptr;
    _deleteNativeHeightmap(nativeHeightmap);
  }

  void _requireCoordinates(int x, int y) {
    requireValidTcodHeightmapCoordinates(
      width: width,
      height: height,
      x: x,
      y: y,
    );
  }

  void _requireSameSize(TcodHeightmap other, String name) {
    if (other.width != width || other.height != height) {
      throw ArgumentError.value(
        '${other.width}x${other.height}',
        name,
        'must match this heightmap size ${width}x$height',
      );
    }
  }

  void _requireHillArgs({
    required double x,
    required double y,
    required double radius,
    required double height,
  }) {
    requireFiniteTcodHeightmapValue(x, 'x');
    requireFiniteTcodHeightmapValue(y, 'y');
    requirePositiveFiniteTcodHeightmapValue(radius, 'radius');
    requireFiniteTcodHeightmapValue(height, 'height');
  }

  void _requireFbmArgs({
    required double mulX,
    required double mulY,
    required double addX,
    required double addY,
    required double octaves,
    required double delta,
    required double scale,
  }) {
    requireFiniteTcodHeightmapValue(mulX, 'mulX');
    requireFiniteTcodHeightmapValue(mulY, 'mulY');
    requireFiniteTcodHeightmapValue(addX, 'addX');
    requireFiniteTcodHeightmapValue(addY, 'addY');
    requirePositiveFiniteTcodHeightmapValue(octaves, 'octaves');
    requireFiniteTcodHeightmapValue(delta, 'delta');
    requireFiniteTcodHeightmapValue(scale, 'scale');
  }
}

TcodHeightmap createTcodHeightmapForTest({
  required int width,
  required int height,
  required CreateNativeHeightmapCallback createNativeHeightmap,
  required DeleteNativeHeightmapCallback deleteNativeHeightmap,
  HeightmapCellQueryCallback getValue = _unsupportedCellQuery,
  HeightmapInterpolatedQueryCallback getInterpolatedValue =
      _unsupportedInterpolatedQuery,
  HeightmapSetValueCallback setValue = _noopSetValue,
  HeightmapCellQueryCallback getSlope = _unsupportedCellQuery,
  HeightmapNormalCallback getNormal = _unsupportedNormal,
  HeightmapMinMaxCallback getMinMax = _unsupportedMinMax,
  HeightmapCountCellsCallback countCells = _unsupportedCountCells,
  HeightmapHasLandOnBorderCallback hasLandOnBorder =
      _unsupportedHasLandOnBorder,
  HeightmapVoidCallback clear = _noopVoid,
  HeightmapValueCallback add = _noopValue,
  HeightmapValueCallback scale = _noopValue,
  HeightmapRangeCallback clamp = _noopRange,
  HeightmapRangeCallback normalize = _noopRange,
  HeightmapCopyCallback copyFrom = _noopCopy,
  HeightmapCombineCallback addHeightmap = _noopCombine,
  HeightmapCombineCallback multiplyHeightmap = _noopCombine,
  HeightmapLerpCallback lerpHeightmap = _noopLerp,
  HeightmapHillCallback addHill = _noopHill,
  HeightmapHillCallback digHill = _noopHill,
  HeightmapDigBezierCallback digBezier = _noopDigBezier,
  HeightmapRainErosionCallback rainErosion = _noopRainErosion,
  HeightmapKernelTransformCallback kernelTransform = _noopKernelTransform,
  HeightmapAddVoronoiCallback addVoronoi = _noopAddVoronoi,
  HeightmapMidPointDisplacementCallback midPointDisplacement =
      _noopMidPointDisplacement,
  HeightmapFbmCallback addFbm = _noopFbm,
  HeightmapFbmCallback scaleFbm = _noopFbm,
}) {
  return _createTcodHeightmap(
    width: width,
    height: height,
    createNativeHeightmap: createNativeHeightmap,
    deleteNativeHeightmap: deleteNativeHeightmap,
    getValue: getValue,
    getInterpolatedValue: getInterpolatedValue,
    setValue: setValue,
    getSlope: getSlope,
    getNormal: getNormal,
    getMinMax: getMinMax,
    countCells: countCells,
    hasLandOnBorder: hasLandOnBorder,
    clear: clear,
    add: add,
    scale: scale,
    clamp: clamp,
    normalize: normalize,
    copyFrom: copyFrom,
    addHeightmap: addHeightmap,
    multiplyHeightmap: multiplyHeightmap,
    lerpHeightmap: lerpHeightmap,
    addHill: addHill,
    digHill: digHill,
    digBezier: digBezier,
    rainErosion: rainErosion,
    kernelTransform: kernelTransform,
    addVoronoi: addVoronoi,
    midPointDisplacement: midPointDisplacement,
    addFbm: addFbm,
    scaleFbm: scaleFbm,
  );
}

TcodHeightmap _createTcodHeightmap({
  TcodHeightmapNativeCalls? nativeCalls,
  required int width,
  required int height,
  required CreateNativeHeightmapCallback createNativeHeightmap,
  required DeleteNativeHeightmapCallback deleteNativeHeightmap,
  HeightmapCellQueryCallback? getValue,
  HeightmapInterpolatedQueryCallback? getInterpolatedValue,
  HeightmapSetValueCallback? setValue,
  HeightmapCellQueryCallback? getSlope,
  HeightmapNormalCallback? getNormal,
  HeightmapMinMaxCallback? getMinMax,
  HeightmapCountCellsCallback? countCells,
  HeightmapHasLandOnBorderCallback? hasLandOnBorder,
  HeightmapVoidCallback? clear,
  HeightmapValueCallback? add,
  HeightmapValueCallback? scale,
  HeightmapRangeCallback? clamp,
  HeightmapRangeCallback? normalize,
  HeightmapCopyCallback? copyFrom,
  HeightmapCombineCallback? addHeightmap,
  HeightmapCombineCallback? multiplyHeightmap,
  HeightmapLerpCallback? lerpHeightmap,
  HeightmapHillCallback? addHill,
  HeightmapHillCallback? digHill,
  HeightmapDigBezierCallback? digBezier,
  HeightmapRainErosionCallback? rainErosion,
  HeightmapKernelTransformCallback? kernelTransform,
  HeightmapAddVoronoiCallback? addVoronoi,
  HeightmapMidPointDisplacementCallback? midPointDisplacement,
  HeightmapFbmCallback? addFbm,
  HeightmapFbmCallback? scaleFbm,
}) {
  requirePositiveTcodHeightmapDimension(width, 'width');
  requirePositiveTcodHeightmapDimension(height, 'height');

  final nativeHeightmap = createNativeHeightmap(width: width, height: height);
  final heightmap = TcodHeightmap._(
    width,
    height,
    nativeHeightmap,
    deleteNativeHeightmap,
    getValue ?? ((x, y) => nativeCalls!.getValue(nativeHeightmap, x, y)),
    getInterpolatedValue ??
        ((x, y) => nativeCalls!.getInterpolatedValue(nativeHeightmap, x, y)),
    setValue ??
        ((x, y, value) => nativeCalls!.setValue(nativeHeightmap, x, y, value)),
    getSlope ?? ((x, y) => nativeCalls!.getSlope(nativeHeightmap, x, y)),
    getNormal ??
        ((x, y, {required waterLevel}) => nativeCalls!.getNormal(
          nativeHeightmap,
          x,
          y,
          waterLevel: waterLevel,
        )),
    getMinMax ?? (() => nativeCalls!.getMinMax(nativeHeightmap)),
    countCells ??
        ({required min, required max}) =>
            nativeCalls!.countCells(nativeHeightmap, min: min, max: max),
    hasLandOnBorder ??
        ({required waterLevel}) => nativeCalls!.hasLandOnBorder(
          nativeHeightmap,
          waterLevel: waterLevel,
        ),
    clear ?? (() => nativeCalls!.clear(nativeHeightmap)),
    add ?? ((value) => nativeCalls!.add(nativeHeightmap, value)),
    scale ?? ((value) => nativeCalls!.scale(nativeHeightmap, value)),
    clamp ??
        ({required min, required max}) =>
            nativeCalls!.clamp(nativeHeightmap, min: min, max: max),
    normalize ??
        ({required min, required max}) =>
            nativeCalls!.normalize(nativeHeightmap, min: min, max: max),
    copyFrom ?? ((source) => nativeCalls!.copy(source, nativeHeightmap)),
    addHeightmap ??
        ((other, output) =>
            nativeCalls!.addHeightmap(nativeHeightmap, other, output)),
    multiplyHeightmap ??
        ((other, output) =>
            nativeCalls!.multiplyHeightmap(nativeHeightmap, other, output)),
    lerpHeightmap ??
        ((other, output, {required coefficient}) => nativeCalls!.lerpHeightmap(
          nativeHeightmap,
          other,
          output,
          coefficient: coefficient,
        )),
    addHill ??
        ({required x, required y, required radius, required height}) =>
            nativeCalls!.addHill(
              nativeHeightmap,
              x: x,
              y: y,
              radius: radius,
              height: height,
            ),
    digHill ??
        ({required x, required y, required radius, required height}) =>
            nativeCalls!.digHill(
              nativeHeightmap,
              x: x,
              y: y,
              radius: radius,
              height: height,
            ),
    digBezier ??
        ((
          points, {
          required startRadius,
          required startDepth,
          required endRadius,
          required endDepth,
        }) => nativeCalls!.digBezier(
          nativeHeightmap,
          points,
          startRadius: startRadius,
          startDepth: startDepth,
          endRadius: endRadius,
          endDepth: endDepth,
        )),
    rainErosion ??
        ({
          required dropCount,
          required erosionCoefficient,
          required sedimentationCoefficient,
          required random,
        }) => nativeCalls!.rainErosion(
          nativeHeightmap,
          dropCount: dropCount,
          erosionCoefficient: erosionCoefficient,
          sedimentationCoefficient: sedimentationCoefficient,
          random: random,
        ),
    kernelTransform ??
        ((kernel, {required minLevel, required maxLevel}) =>
            nativeCalls!.kernelTransform(
              nativeHeightmap,
              kernel,
              minLevel: minLevel,
              maxLevel: maxLevel,
            )),
    addVoronoi ??
        ({required pointCount, required coefficients, required random}) =>
            nativeCalls!.addVoronoi(
              nativeHeightmap,
              pointCount: pointCount,
              coefficients: coefficients,
              random: random,
            ),
    midPointDisplacement ??
        ({required random, required roughness}) =>
            nativeCalls!.midPointDisplacement(
              nativeHeightmap,
              random: random,
              roughness: roughness,
            ),
    addFbm ??
        ((
          noise, {
          required mulX,
          required mulY,
          required addX,
          required addY,
          required octaves,
          required delta,
          required scale,
        }) => nativeCalls!.addFbm(
          nativeHeightmap,
          noise,
          mulX: mulX,
          mulY: mulY,
          addX: addX,
          addY: addY,
          octaves: octaves,
          delta: delta,
          scale: scale,
        )),
    scaleFbm ??
        ((
          noise, {
          required mulX,
          required mulY,
          required addX,
          required addY,
          required octaves,
          required delta,
          required scale,
        }) => nativeCalls!.scaleFbm(
          nativeHeightmap,
          noise,
          mulX: mulX,
          mulY: mulY,
          addX: addX,
          addY: addY,
          octaves: octaves,
          delta: delta,
          scale: scale,
        )),
  );
  heightmap.registerNativeFinalizer(nativeHeightmap, deleteNativeHeightmap);
  return heightmap;
}

ffi.Pointer<bindings.TCOD_heightmap_t> nativeHeightmapHandleForOperation(
  TcodHeightmap heightmap, {
  required String operation,
}) {
  heightmap.ensureNotDisposed(operation);
  return heightmap._nativeHeightmap;
}

ffi.Pointer<bindings.TCOD_Random> _nativeRandom(
  TcodRandom? random,
  String operation,
) {
  if (random == null) {
    return ffi.nullptr;
  }
  return nativeRandomHandleForOperation(random, operation: operation);
}

double _unsupportedCellQuery(int x, int y) {
  throw UnsupportedError('Heightmap cell query is not configured.');
}

double _unsupportedInterpolatedQuery(double x, double y) {
  throw UnsupportedError('Heightmap interpolated query is not configured.');
}

void _noopSetValue(int x, int y, double value) {}

({double x, double y, double z}) _unsupportedNormal(
  double x,
  double y, {
  required double waterLevel,
}) {
  throw UnsupportedError('Heightmap normal query is not configured.');
}

({double min, double max}) _unsupportedMinMax() {
  throw UnsupportedError('Heightmap min/max query is not configured.');
}

int _unsupportedCountCells({required double min, required double max}) {
  throw UnsupportedError('Heightmap cell counting is not configured.');
}

bool _unsupportedHasLandOnBorder({required double waterLevel}) {
  throw UnsupportedError('Heightmap border query is not configured.');
}

void _noopVoid() {}

void _noopValue(double value) {}

void _noopRange({required double min, required double max}) {}

void _noopCopy(ffi.Pointer<bindings.TCOD_heightmap_t> source) {}

void _noopCombine(
  ffi.Pointer<bindings.TCOD_heightmap_t> other,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
) {}

void _noopLerp(
  ffi.Pointer<bindings.TCOD_heightmap_t> other,
  ffi.Pointer<bindings.TCOD_heightmap_t> output, {
  required double coefficient,
}) {}

void _noopHill({
  required double x,
  required double y,
  required double radius,
  required double height,
}) {}

void _noopDigBezier(
  List<({int x, int y})> points, {
  required double startRadius,
  required double startDepth,
  required double endRadius,
  required double endDepth,
}) {}

void _noopRainErosion({
  required int dropCount,
  required double erosionCoefficient,
  required double sedimentationCoefficient,
  required ffi.Pointer<bindings.TCOD_Random> random,
}) {}

void _noopKernelTransform(
  List<({int dx, int dy, double weight})> kernel, {
  required double minLevel,
  required double maxLevel,
}) {}

void _noopAddVoronoi({
  required int pointCount,
  required List<double> coefficients,
  required ffi.Pointer<bindings.TCOD_Random> random,
}) {}

void _noopMidPointDisplacement({
  required ffi.Pointer<bindings.TCOD_Random> random,
  required double roughness,
}) {}

void _noopFbm(
  ffi.Pointer<bindings.TCOD_Noise> noise, {
  required double mulX,
  required double mulY,
  required double addX,
  required double addY,
  required double octaves,
  required double delta,
  required double scale,
}) {}
