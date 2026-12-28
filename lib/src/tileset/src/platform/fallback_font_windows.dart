import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import '../../../runtime/src/tcod_exception.dart';

// Win32 predefined HKEYs are sign-extended 32-bit constants on Win64.
const _currentUser = -2147483647;
const _localMachine = -2147483646;
const _fontsKey = r'SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts';

final _regGetValue = DynamicLibrary.open('advapi32.dll')
    .lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Utf16>,
        Uint32,
        Pointer<Uint32>,
        Pointer<Void>,
        Pointer<Uint32>,
      ),
      int Function(
        int,
        Pointer<Utf16>,
        Pointer<Utf16>,
        int,
        Pointer<Uint32>,
        Pointer<Void>,
        Pointer<Uint32>,
      )
    >('RegGetValueW');

/// Prefer the current user's regular face over a machine-wide installation.
String? resolve(
  String? family, {
  String? systemRoot,
  String? localAppData,
  String? Function(int, String) readValue = _readFontValue,
}) {
  final root = systemRoot ?? Platform.environment['SystemRoot'];
  if (family == null) {
    return root == null || root.isEmpty ? null : '$root\\Fonts\\LUCON.TTF';
  }
  localAppData ??= Platform.environment['LOCALAPPDATA'];

  for (final hive in [_currentUser, _localMachine]) {
    for (final face in [family, '$family Regular']) {
      for (final suffix in [' (TrueType)', ' (OpenType)', '']) {
        final file = readValue(hive, '$face$suffix');
        if (file == null || file.isEmpty) continue;
        if (file.startsWith(r'\\') ||
            RegExp(r'^[A-Za-z]:[\\/]').hasMatch(file)) {
          return file;
        }
        if (hive == _localMachine) {
          if (root == null || root.isEmpty) continue;
          return '$root\\Fonts\\$file';
        }
        if (localAppData != null) {
          return '$localAppData\\Microsoft\\Windows\\Fonts\\$file';
        }
      }
    }
  }
  return null;
}

String? _readFontValue(int hive, String name) => using((arena) {
  const regSz = 0x00000002; // RRF_RT_REG_SZ
  const notFound = 2; // ERROR_FILE_NOT_FOUND
  const capacity = 32768;
  final data = arena<Uint16>(capacity);
  final size = arena<Uint32>()..value = capacity * sizeOf<Uint16>();
  final status = _regGetValue(
    hive,
    _fontsKey.toNativeUtf16(allocator: arena),
    name.toNativeUtf16(allocator: arena),
    regSz,
    nullptr,
    data.cast(),
    size,
  );
  if (status == notFound) return null;
  if (status != 0) {
    throw TcodException(
      'Cannot read Windows font "$name".',
      cause: OSError('RegGetValueW', status),
    );
  }
  return data.cast<Utf16>().toDartString();
});
