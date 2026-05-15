# Third-Party Notices

`dart_tcod` can publish bundled desktop runtime packages under `tcod/`. These
packages contain `libtcod` and the native runtime dependencies needed by the
supported desktop targets.

Each runtime package should include a `licenses/` directory with the exact
license or copyright files copied from the build inputs used for that package.
At release time, validate this with:

```sh
dart run tool/validate_runtime_package.dart --target <target>
```

## Bundled Runtime Components

The current runtime package policy includes these components:

- `libtcod` - BSD 3-Clause License.
- SDL3 - zlib-style SDL license.
- zlib - zlib License.
- utf8proc - MIT-style license with Unicode data notice.
- lodepng - zlib-style license, linked into `libtcod` when enabled.
- stb - MIT or public-domain dual license, linked into `libtcod` when enabled.

The canonical notice files for a produced runtime package are:

- `licenses/libtcod-LICENSE.txt`
- `licenses/SDL3-LICENSE.txt`
- `licenses/SDL3-copyright.txt`
- `licenses/zlib-copyright.txt`
- `licenses/utf8proc-copyright.txt`
- `licenses/lodepng-copyright.txt`
- `licenses/stb-copyright.txt`

## Source Inputs

Development source checkouts are not published as package contents:

- `libtcod/` is the pinned upstream source checkout used for headers, docs, and
  runtime builds.
- `SDL/` is the pinned SDL checkout used for FFI generation.

The source checkouts include their own license files, but published packages
should rely on the top-level `LICENSE`, this notice file, and per-runtime
`tcod/libtcod-*/licenses/` files.
