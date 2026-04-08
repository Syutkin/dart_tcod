# Bundled Desktop Binaries

Place prebuilt `libtcod` desktop binaries in this directory when testing the
bundled-asset loading path locally.

Expected layout:

- `native/linux/libtcod.so`
- `native/macos/libtcod.dylib`
- `native/windows/libtcod.dll`

The runtime loader checks these paths before falling back to system-installed
library names. The build hook also declares these files as bundled dynamic
assets when they exist.
