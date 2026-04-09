import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:test/test.dart';

void main() {
  group('OwnedNativeResource', () {
    test('guarded use succeeds before disposal', () {
      final resource = FakeOwnedNativeResource();

      expect(resource.touch(), 'ok');
      expect(resource.cleanupCalls, 0);
    });

    test('first dispose releases the resource exactly once', () {
      final resource = FakeOwnedNativeResource();

      resource.dispose();

      expect(resource.cleanupCalls, 1);
    });

    test('second dispose is a no-op', () {
      final resource = FakeOwnedNativeResource();

      resource.dispose();
      resource.dispose();

      expect(resource.cleanupCalls, 1);
    });

    test('guarded use after disposal throws TcodDisposedException', () {
      final resource = FakeOwnedNativeResource();
      resource.dispose();

      expect(
        () => resource.touch(),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'FakeOwnedNativeResource',
              )
              .having((error) => error.operation, 'operation', 'touch'),
        ),
      );
    });

    test('failed cleanup still leaves the resource disposed', () {
      final resource = ThrowingOwnedNativeResource();

      expect(resource.touch(), 'ok');
      expect(resource.cleanupCalls, 0);

      expect(resource.dispose, throwsStateError);
      expect(resource.cleanupCalls, 1);
      expect(resource.dispose, returnsNormally);
      expect(resource.cleanupCalls, 1);
      expect(() => resource.touch(), throwsA(isA<TcodDisposedException>()));
    });

    test('exception text includes the resource type and operation name', () {
      final resource = FakeOwnedNativeResource();
      resource.dispose();

      expect(
        () => resource.touch(),
        throwsA(
          isA<TcodDisposedException>().having(
            (error) => error.toString(),
            'toString',
            allOf(contains('FakeOwnedNativeResource'), contains('touch')),
          ),
        ),
      );
    });
  });
}

final class FakeOwnedNativeResource extends OwnedNativeResource {
  int cleanupCalls = 0;

  String touch() {
    ensureNotDisposed('touch');
    return 'ok';
  }

  @override
  void disposeResource() {
    cleanupCalls++;
  }
}

final class ThrowingOwnedNativeResource extends OwnedNativeResource {
  int cleanupCalls = 0;

  String touch() {
    ensureNotDisposed('touch');
    return 'ok';
  }

  @override
  void disposeResource() {
    cleanupCalls++;
    throw StateError('cleanup failed');
  }
}
