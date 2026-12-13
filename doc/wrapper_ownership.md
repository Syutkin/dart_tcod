# Wrapper Ownership Rules

This guide defines ownership conventions for safe public Dart wrappers around
native `libtcod` resources. Follow these rules when adding future public API
types.

## Owned Resource Wrappers

Public wrappers that own native allocations must extend `OwnedNativeResource`.
The wrapper owns the native pointer returned by its factory and must release it
with the matching native destructor.

Owned wrappers must expose `dispose()` as the only public release API.
`dispose()` is deterministic, idempotent, and should be called by users when a
resource is no longer needed.

Native finalizers are only a best-effort fallback for leaked wrappers. They are
not a replacement for explicit `dispose()`, and public docs should continue to
describe disposal as the primary cleanup path.

Every public method that touches native state must guard access with
`ensureNotDisposed(...)`. Internal handle helpers must do the same before
returning a raw native handle.

## Borrowed Resources

Wrapper arguments passed into native calls are borrowed by default. The caller
keeps ownership unless the method explicitly documents a transfer.

Borrowing a wrapper for a native call must not dispose, retain, or transfer the
borrowed pointer. If a native API requires retained ownership, the public Dart
method must document that ownership transfer before exposing it.

Native buffer views are borrowed from their owner. They must validate the owner
before access and become invalid once the owner is disposed.

## Dart-Owned Types

Immutable value, configuration, and event types are Dart-owned. They must not
extend `OwnedNativeResource`, expose `dispose()`, or retain native pointers.

Temporary native allocations, such as UTF-8 strings and out pointers, belong in
scoped native-call helpers. Temporary pointers must not escape their allocation
scope.

## Public API Boundaries

Public APIs must not expose raw `ffi.Pointer` handles. Raw handles stay inside
`lib/src/` and should only cross wrapper boundaries through internal helper
functions that enforce disposal checks.

For SDL interoperability, `TcodSdlRenderer.address` exposes the integer
address of a borrowed renderer after checking its owner. Callers must keep
the context alive while using the address and release the renderer through
the context's `dispose()`.

Destructor-only native functions should normally remain internal. Public Dart
APIs should express lifecycle through owned resource wrappers and `dispose()`
rather than one public method per native destructor.
