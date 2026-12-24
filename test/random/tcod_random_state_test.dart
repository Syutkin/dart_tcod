import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/random/src/tcod_random.dart' as internal;
import 'package:test/test.dart';

Uint8List _fixture({bool cmwc = false}) {
  final bytes = Uint8List(cmwc ? 16403 : 2511);
  bytes.setAll(0, [
    0x54,
    0x43,
    0x52,
    0x53,
    0,
    1,
    if (cmwc) ...[1, 4, 0x0f, 0xff] else ...[0, 4, 2, 0x70],
    ...[1, 0x89, 0xab, 0xcd, 0xef],
    if (cmwc) ...[1, 2, 3, 4],
    0xde,
    0xad,
    0xbe,
    0xef,
  ]);
  bytes.setAll(bytes.length - 4, [0xff, 0xff, 0xff, 0xff]);
  return bytes;
}

void main() {
  group('TcodRandomState version 1', () {
    for (final cmwc in [false, true]) {
      test(
        'decodes fixed big-endian fields and owns its data (cmwc=$cmwc)',
        () {
          final expected = _fixture(cmwc: cmwc);
          final buffer = Uint8List(expected.length + 2)..setAll(1, expected);
          final state = TcodRandomState.fromBytes(
            Uint8List.sublistView(buffer, 1, buffer.length - 1),
          );
          buffer.fillRange(0, buffer.length, 0);
          expect(state.seed, 0x89abcdef);
          expect(
            state.algorithm,
            cmwc
                ? TcodRandomAlgorithm.cmwc
                : TcodRandomAlgorithm.mersenneTwister,
          );
          expect(
            state.distribution,
            TcodRandomDistribution.gaussianRangeInverse,
          );
          final encoded = state.toBytes();
          expect(encoded, expected);
          encoded.fillRange(0, encoded.length, 0);
          var calls = 0;
          final random = internal.createTcodRandomForTest(
            createNativeRandom:
                ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                    ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC047),
            deleteNativeRandom: (_) {},
            restoreNativeRandomState: (_, pointer) {
              calls++;
              final native = pointer.ref.mt_cmwc;
              expect(native.algorithmAsInt, cmwc ? 1 : 0);
              expect(native.distributionAsInt, 4);
              expect(cmwc ? native.cur : native.cur_mt, cmwc ? 4095 : 624);
              if (cmwc) expect(native.c, 0x01020304);
              expect(cmwc ? native.Q[0] : native.mt[0], 0xdeadbeef);
              expect(cmwc ? native.Q[4095] : native.mt[623], 0xffffffff);
            },
          );
          addTearDown(random.dispose);
          random.restoreState(state);
          random.restoreState(state);
          expect(calls, 2);
          expect(random.seed, state.seed);
          expect(
            random.algorithm,
            cmwc
                ? TcodRandomAlgorithm.cmwc
                : TcodRandomAlgorithm.mersenneTwister,
          );
          expect(
            random.distribution,
            TcodRandomDistribution.gaussianRangeInverse,
          );
          expect(state.toBytes(), expected);
        },
      );
    }

    test('failed restore preserves the original configuration', () {
      final random = internal.createTcodRandomForTest(
        seed: 42,
        distribution: TcodRandomDistribution.linear,
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC047),
        deleteNativeRandom: (_) {},
        restoreNativeRandomState: (_, _) => throw StateError('restore failed'),
      );
      addTearDown(random.dispose);
      final state = TcodRandomState.fromBytes(_fixture(cmwc: true));
      expect(() => random.restoreState(state), throwsStateError);
      expect(random.seed, 42);
      expect(random.algorithm, TcodRandomAlgorithm.mersenneTwister);
      expect(random.distribution, TcodRandomDistribution.linear);
    });

    test('rejects invalid headers, lengths, cursors and state data', () {
      for (final bytes in [
        Uint8List(0),
        _fixture()..[0] = 0,
        _fixture()..[5] = 2,
        _fixture()..[6] = 2,
        _fixture()..[7] = 5,
        _fixture()..[9] = 0x71,
        _fixture(cmwc: true)..[8] = 0x10,
        _fixture()..[10] = 2,
        _fixture()..[10] = 0,
        _fixture(cmwc: true)..[15] = 0xff,
        _fixture()..fillRange(15, 2511, 0),
        _fixture().sublist(0, 2510),
        Uint8List(2512)..setAll(0, _fixture()),
      ]) {
        expect(() => TcodRandomState.fromBytes(bytes), throwsFormatException);
      }
    });
  });
}
