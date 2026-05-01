import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  group('NativeAllocationScope', () {
    test('allocate returns writable zero-initialized memory for scalars', () {
      final scope = NativeAllocationScope();
      addTearDown(scope.close);

      final pointer = scope.allocate<ffi.Int>();

      expect(pointer.value, 0);

      pointer.value = 42;

      expect(pointer.value, 42);
    });

    test(
      'allocate returns writable zero-initialized memory for registered structs',
      () {
        final scope = NativeAllocationScope();
        addTearDown(scope.close);

        final pointer = scope.allocate<bindings.TCOD_ViewportOptions>();

        expect(pointer.ref.tcod_version, 0);
        expect(pointer.ref.keep_aspect, isFalse);
        expect(pointer.ref.integer_scaling, isFalse);
        expect(pointer.ref.clear_color.r, 0);
        expect(pointer.ref.clear_color.g, 0);
        expect(pointer.ref.clear_color.b, 0);
        expect(pointer.ref.clear_color.a, 0);
        expect(pointer.ref.align_x, 0);
        expect(pointer.ref.align_y, 0);

        pointer.ref
          ..tcod_version = 3
          ..keep_aspect = true
          ..integer_scaling = true
          ..clear_color.r = 10
          ..clear_color.g = 20
          ..clear_color.b = 30
          ..clear_color.a = 40
          ..align_x = 0.25
          ..align_y = 0.75;

        expect(pointer.ref.tcod_version, 3);
        expect(pointer.ref.keep_aspect, isTrue);
        expect(pointer.ref.integer_scaling, isTrue);
        expect(pointer.ref.clear_color.r, 10);
        expect(pointer.ref.clear_color.g, 20);
        expect(pointer.ref.clear_color.b, 30);
        expect(pointer.ref.clear_color.a, 40);
        expect(pointer.ref.align_x, closeTo(0.25, 0.00001));
        expect(pointer.ref.align_y, closeTo(0.75, 0.00001));
      },
    );

    test('allocateOutPointer starts null and can hold a native pointer', () {
      final scope = NativeAllocationScope();
      addTearDown(scope.close);

      final outPointer = scope.allocateOutPointer<ffi.Int>();
      final pointee = scope.allocate<ffi.Int>()..value = 7;

      expect(outPointer.value, ffi.nullptr);

      outPointer.value = pointee;

      expect(outPointer.value.address, pointee.address);
      expect(outPointer.value.value, 7);
    });

    test('allocateUtf8 round-trips UTF-8 strings', () {
      final scope = NativeAllocationScope();
      addTearDown(scope.close);

      final pointer = scope.allocateUtf8('tcod Привет');

      expect(pointer.cast<pkg_ffi.Utf8>().toDartString(), 'tcod Привет');
    });

    test(
      'withNativeAllocationScope frees tracked allocations on normal return',
      () {
        final allocator = TrackingAllocator();

        final result = withNativeAllocationScope((scope) {
          scope.allocate<ffi.Int>();
          scope.allocateUtf8('normal');
          scope.allocateOutPointer<ffi.Int>();
          return 123;
        }, allocator: allocator);

        expect(result, 123);
        expect(
          allocator.freedAddresses,
          equals(allocator.allocatedAddresses.reversed.toList()),
        );
      },
    );

    test(
      'withNativeAllocationScope frees tracked allocations when the callback throws',
      () {
        final allocator = TrackingAllocator();

        expect(
          () => withNativeAllocationScope((scope) {
            scope.allocate<ffi.Int>();
            scope.allocateUtf8('throw');
            throw StateError('boom');
          }, allocator: allocator),
          throwsStateError,
        );

        expect(
          allocator.freedAddresses,
          equals(allocator.allocatedAddresses.reversed.toList()),
        );
      },
    );

    test('close frees tracked allocations in reverse order', () {
      final allocator = TrackingAllocator();
      final scope = NativeAllocationScope(allocator: allocator);

      scope.allocate<ffi.Int>();
      scope.allocateUtf8('lifo');
      scope.allocateOutPointer<ffi.Int>();

      scope.close();

      expect(
        allocator.freedAddresses,
        equals(allocator.allocatedAddresses.reversed.toList()),
      );
    });

    test('close is idempotent', () {
      final allocator = TrackingAllocator();
      final scope = NativeAllocationScope(allocator: allocator);

      scope.allocate<ffi.Int>();
      scope.allocateUtf8('idempotent');

      scope.close();
      final freedAfterFirstClose = List<int>.from(allocator.freedAddresses);

      scope.close();

      expect(allocator.freedAddresses, equals(freedAfterFirstClose));
    });
  });
}

final class TrackingAllocator implements ffi.Allocator {
  final List<int> allocatedAddresses = <int>[];
  final List<int> freedAddresses = <int>[];

  @override
  ffi.Pointer<T> allocate<T extends ffi.NativeType>(
    int byteCount, {
    int? alignment,
  }) {
    final pointer = pkg_ffi.calloc.allocate<T>(byteCount, alignment: alignment);
    allocatedAddresses.add(pointer.address);
    return pointer;
  }

  @override
  void free(ffi.Pointer pointer) {
    freedAddresses.add(pointer.address);
    pkg_ffi.calloc.free(pointer);
  }
}
