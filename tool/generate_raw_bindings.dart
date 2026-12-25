import 'dart:io';

import 'package:ffigen/ffigen.dart';

Future<void> main() async {
  final packageRoot = Platform.script.resolve('../');
  final clang = await Process.run('clang', const ['-print-resource-dir']);
  if (clang.exitCode != 0) {
    stderr.write(clang.stderr);
    exit(clang.exitCode);
  }
  final resourceDirectory = (clang.stdout as String).trim();
  final includeDirectory = Directory(resourceDirectory).uri.resolve('include/');
  if (!File.fromUri(includeDirectory.resolve('stddef.h')).existsSync()) {
    throw StateError('Clang standard headers not found in $includeDirectory.');
  }

  await FfiGenerator(
    input: Input(
      entryPoints: [packageRoot.resolve('tool/headers/tcod_event_ffi_shim.h')],
      compilerOptions: [
        '-I${packageRoot.resolve('libtcod/src').toFilePath()}',
        '-I${packageRoot.resolve('libtcod/src/libtcod').toFilePath()}',
        '-I${packageRoot.resolve('SDL/include').toFilePath()}',
        '-I${includeDirectory.toFilePath()}',
      ],
    ),
    output: Output(
      dart: DartOutput(
        path: packageRoot.resolve('lib/src/bindings/tcod.g.dart'),
      ),
      style: DynamicLibraryBindings(
        wrapperName: 'TcodBindings',
        wrapperDocComment: 'Bindings to libtcod C API.',
      ),
      commentType: CommentType(CommentStyle.any, CommentLength.brief),
      preamble: '// ignore_for_file: type=lint',
    ),
    visitors: [
      Visitor(
        func: (node) {
          final name = node.originalName;
          node.isIncluded =
              (_isTcod(name) && !_isExcludedFunction(name)) ||
              _sdlFunctions.contains(name);
        },
        struct: (node) {
          final name = node.originalName;
          node.isIncluded =
              (_isTcod(name) &&
                  name != 'TCOD_Pathfinder' &&
                  !name.contains('Internal')) ||
              _sdlStructs.contains(name);
        },
        union: (node) {
          node.isIncluded =
              _isTcod(node.originalName) ||
              _sdlUnions.contains(node.originalName);
        },
        enumClass: (node) {
          node.isIncluded =
              _isTcod(node.originalName) ||
              _sdlEnums.contains(node.originalName);
          node.silenceWarning = true;
        },
        macroConstant: (node) {
          node.isIncluded =
              _isTcod(node.originalName) ||
              _sdlMacros.contains(node.originalName);
        },
        typealias: (node) {
          node.isIncluded =
              _isTcod(node.originalName) ||
                  _sdlTypedefs.contains(node.originalName)
              ? TypealiasInclude.ifUsed
              : TypealiasInclude.never;
        },
      ),
    ],
  ).generate();
}

bool _isTcod(String name) => name.startsWith('TCOD_');

bool _isExcludedFunction(String name) =>
    _excludedFunctions.contains(name) ||
    _excludedFunctionPrefixes.any(name.startsWith);

const _excludedFunctionPrefixes = {
  // TcodPathfinder now uses TCOD_frontier_* from libtcod.
  'TCOD_pf_',
};

const _excludedFunctions = {
  // Deprecated drawing helpers replaced by TCOD_console_draw_rect_rgb.
  'TCOD_console_rect',
  'TCOD_console_hline',
  'TCOD_console_vline',
  // Internal functions missing from the libtcod 2.3.4 release binaries.
  'TCOD_color_alpha_blend',
  'TCOD_console_resize_',
  'TCOD_context_new_',
  'TCOD_tileset_notify_tile_changed',
  'TCOD_tileset_observer_delete',
  'TCOD_tileset_observer_new',
  'TCOD_tileset_reserve',
  // Exported functions with empty implementations.
  'TCOD_sys_startup',
  'TCOD_console_disable_keyboard_repeat',
  'TCOD_console_set_keyboard_repeat',
  'TCOD_console_set_dirty',
  'TCOD_heightmap_islandify',
  'TCOD_mouse_includes_touch',
};

const _sdlFunctions = {
  'SDL_CreateSurface',
  'SDL_DestroySurface',
  'SDL_DestroyTexture',
  'SDL_GetError',
  'SDL_PollEvent',
  'SDL_PumpEvents',
  'SDL_WaitEvent',
  'SDL_WaitEventTimeout',
  'SDL_GetKeyboardState',
  'SDL_GetModState',
  'SDL_GetMouseState',
  'SDL_GetTicksNS',
  'SDL_GetWindowFlags',
  'SDL_SetWindowFullscreen',
  'SDL_SetWindowResizable',
  'SDL_SetWindowBordered',
  'SDL_SetWindowMouseGrab',
  'SDL_ShowWindow',
  'SDL_HideWindow',
  'SDL_MaximizeWindow',
  'SDL_MinimizeWindow',
  'SDL_RestoreWindow',
};

const _sdlStructs = {
  'SDL_CommonEvent',
  'SDL_KeyboardEvent',
  'SDL_MouseButtonEvent',
  'SDL_MouseMotionEvent',
  'SDL_MouseWheelEvent',
  'SDL_QuitEvent',
  // Keep the transitive surface types emitted by the previous generator.
  'SDL_Rect',
  'SDL_Surface',
};

const _sdlUnions = {'SDL_Event'};

const _sdlEnums = {'SDL_EventType', 'SDL_MouseWheelDirection'};

const _sdlMacros = {
  'SDL_WINDOW_FULLSCREEN',
  'SDL_WINDOW_RESIZABLE',
  'SDL_EVENT_QUIT',
  'SDL_EVENT_KEY_DOWN',
  'SDL_EVENT_KEY_UP',
  'SDL_EVENT_MOUSE_MOTION',
  'SDL_EVENT_MOUSE_BUTTON_DOWN',
  'SDL_EVENT_MOUSE_BUTTON_UP',
  'SDL_EVENT_MOUSE_WHEEL',
};

const _sdlTypedefs = {
  'SDL_KeyboardID',
  'SDL_Keycode',
  'SDL_Keymod',
  'SDL_MouseButtonFlags',
  'SDL_MouseID',
  'SDL_Scancode',
  'SDL_WindowFlags',
  'SDL_WindowID',
};
