# Phase 3 Generated Binding Review

This review records the accepted naming and type-mapping policy for the
internal generated raw bindings in `lib/src/bindings/tcod.g.dart`.

The raw layer is intentionally close to the C API. Public Dart naming,
validation, ownership, and convenience behavior belong in wrapper layers, not
in the generated file.

## Binding Shape

- Keep one internal `TcodBindings` class for the generated surface.
- Keep `lib/src/bindings/tcod.g.dart` internal-only. It must not be exported by
  `package:dart_tcod/dart_tcod.dart`.
- Keep C symbol names intact in raw bindings, including names such as
  `TCOD_context_new`, `TCOD_console_put_rgb`, and `SDL_PollEvent`.
- Use subsystem symbol inventory tests as review boundaries for wrapper-owned
  symbols.
- Do not hand-edit generated bindings. Change `tool/generate_raw_bindings.dart` or the shim
  headers, then regenerate with `dart run tool/generate_raw_bindings.dart`.

## Accepted Type Mappings

- Opaque/native handles may remain as `ffi.Pointer<T>` to generated opaque or
  struct types, for example `ffi.Pointer<TCOD_Tileset>`,
  `ffi.Pointer<TCOD_Console>`, and `TCOD_path_t`.
- `TCOD_color_t` maps to `TCOD_ColorRGB`; `TCOD_ColorRGB` and
  `TCOD_ColorRGBA` stay raw structs with byte channels.
- `TCOD_Error` and other generated enums keep C enum names and integer values.
  Wrappers translate them into Dart exceptions or public enums where needed.
- `SDL_Event` must be generated as an `ffi.Union` with typed event views needed
  by the input wrapper.
- SDL scalar typedefs such as `SDL_WindowID`, `SDL_MouseID`, `SDL_Keycode`,
  `SDL_Keymod`, and `SDL_WindowFlags` stay as generated native typedefs.
- C strings stay as `ffi.Pointer<ffi.Char>` at the raw boundary. Wrapper code
  owns UTF-8 allocation and conversion.
- Out pointers stay raw at the generated boundary. Wrapper code owns scoped
  allocation and result validation.
- Callback typedefs may remain generated as native function pointer typedefs.
  Wrappers should add safe Dart callback APIs only when a public surface needs
  them.

## Known Exceptions

- The generated file can contain private or broad upstream structs because it is
  internal. Wrappers must not read private native fields unless a subsystem
  inventory explicitly owns that dependency.
- Some generated symbols can be declared by headers but unavailable from a
  vendored shared library. Symbol-resolution smoke coverage decides which
  native symbols are safe to depend on at runtime.
- Raw `bool` handling follows the checked-in shim/configuration. Public wrappers
  should expose Dart `bool` semantics and keep raw representation details
  internal.

## Review Gate

Before expanding wrapper-owned raw surface, update or add focused tests that pin
the representative generated names and type shapes. If generation changes a
reviewed mapping, update this review and the subsystem inventory in the same
change set or fix the generation configuration.
