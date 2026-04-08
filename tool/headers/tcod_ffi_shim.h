#ifndef DART_TCOD_FFI_SHIM_H_
#define DART_TCOD_FFI_SHIM_H_

// Map C bool to a one-byte integer for raw ffigen output. This keeps the
// broad generated surface analyzable, while wrappers can later reintroduce
// higher-level bool semantics where needed.
#include <stdint.h>
#define bool uint8_t

#include "../../libtcod/src/libtcod/libtcod.h"
#include "../../libtcod/src/libtcod/wrappers.h"

#undef bool

#endif  // DART_TCOD_FFI_SHIM_H_
