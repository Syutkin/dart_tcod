#ifndef DART_TCOD_EVENT_FFI_SHIM_H_
#define DART_TCOD_EVENT_FFI_SHIM_H_

#include "tcod_ffi_shim.h"

// The root-level SDL checkout is generation-only input. It is not used to
// build or link the vendored runtime binaries directly from this package.
#include <SDL3/SDL_events.h>
#include <SDL3/SDL_error.h>
#include <SDL3/SDL_keyboard.h>
#include <SDL3/SDL_mouse.h>
#include <SDL3/SDL_render.h>
#include <SDL3/SDL_surface.h>
#include <SDL3/SDL_timer.h>
#include <SDL3/SDL_video.h>

#endif  // DART_TCOD_EVENT_FFI_SHIM_H_
