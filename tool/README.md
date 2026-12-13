# Tooling

This directory contains maintenance scripts and checked-in generation config for
internal project tooling.

Current tooling:

- `tool/headers/tcod_ffi_shim.h`: shim header for the public C `libtcod`
  surface used by internal raw generation.
- `tool/headers/tcod_event_ffi_shim.h`: Phase 6 generation shim that layers
  the pinned root-level SDL checkout on top of the normal `libtcod` shim.
- `tool/generate_raw_bindings.dart`: ffigen Dart configuration and entrypoint
  for regenerating `lib/src/bindings/tcod.g.dart`.
- `tool/generate_tileset_charmaps.dart`: reproducible entrypoint for
  regenerating `lib/src/tileset/src/tcod_tileset_charmap.dart` from the
  upstream `libtcod/src/libtcod/tileset.h` header.
- `tool/build_libtcod.dart`: reproducible local CMake/Ninja build for the
  SDL-enabled `libtcod` runtime, using `libtcod/vcpkg` from the recursive
  upstream checkout. By default it builds the current host target and copies the
  runtime into `tcod/<target-package>/<lib-or-bin>/`; pass `--target` to select
  `linux-x64`, `macos-x64`, `macos-arm64`, or `windows-x64`.
- `tool/validate_runtime_package.dart`: validates a produced
  `tcod/libtcod-<version>-<target>/` runtime package layout and, when the
  target matches the current host, loads the packaged library by explicit path.

## Regenerating Raw Bindings

### Symbol selection

When changing the ffigen filters, keep exported public libtcod functions,
including those without Dart wrappers. Exclude internal functions, symbols
unavailable in the bundled libraries, and no-op implementations. Before
excluding a deprecated function, check its callers and verify that the
replacement preserves the behavior they need. Keep the FFI types required
transitively by the retained symbols.

### Generation and checks

Regenerate the raw bindings after changes to the generator, either shim header,
or the pinned upstream headers.

```bash
dart run tool/generate_raw_bindings.dart
```

The generator uses `clang` from PATH to locate the compiler headers and treats
source errors as fatal. The shim headers combine the upstream headers and use
their native C Boolean types.

The command updates `lib/src/bindings/tcod.g.dart`. The SDL event binding test
checks the layout of `SDL_Event`, and the native smoke suite exercises the
event queue and resolves every generated function in the packaged libraries.
Add native behavior tests for changed wrappers. The Runtime layout CI workflow
checks packaged library loading and runs the native smoke suite on Linux,
Windows, and macOS.

```bash
dart test test/bindings
dart run tool/run_smoke_tests.dart
```

Generated raw naming and type-mapping decisions are reviewed in
`.agents/docs/libtcod_phase3_binding_review.md`. Update that review
together with generator or shim changes when a regenerated binding
intentionally changes a reviewed shape.
