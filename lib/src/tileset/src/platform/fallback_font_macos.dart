import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../../../runtime/src/tcod_exception.dart';

typedef _Ref = Pointer<Void>;

final _coreText = DynamicLibrary.open(
  '/System/Library/Frameworks/CoreText.framework/CoreText',
);
final _cf = DynamicLibrary.open(
  '/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation',
);

final _createString = _cf
    .lookupFunction<
      _Ref Function(_Ref, Pointer<Utf8>, Uint32),
      _Ref Function(_Ref, Pointer<Utf8>, int)
    >('CFStringCreateWithCString');
final _release = _cf.lookupFunction<Void Function(_Ref), void Function(_Ref)>(
  'CFRelease',
);
final _getPath = _cf
    .lookupFunction<
      Uint8 Function(_Ref, Uint8, Pointer<Uint8>, IntPtr),
      int Function(_Ref, int, Pointer<Uint8>, int)
    >('CFURLGetFileSystemRepresentation');
final _systemFont = _coreText
    .lookupFunction<
      _Ref Function(Uint32, Double, _Ref),
      _Ref Function(int, double, _Ref)
    >('CTFontCreateUIFontForLanguage');
final _withFamily = _coreText
    .lookupFunction<
      _Ref Function(_Ref, Double, _Ref, _Ref),
      _Ref Function(_Ref, double, _Ref, _Ref)
    >('CTFontCreateCopyWithFamily');
final _copyAttribute = _coreText
    .lookupFunction<_Ref Function(_Ref, _Ref), _Ref Function(_Ref, _Ref)>(
      'CTFontCopyAttribute',
    );
final _urlKey = _coreText.lookup<_Ref>('kCTFontURLAttribute').value;

String? resolve(
  String? family, {
  String? Function(String) lookupFamily = _findFamily,
}) {
  const fallback = '/System/Library/Fonts/SFNSMono.ttf';
  return family == null ? fallback : lookupFamily(family);
}

/// Ask Core Text for the regular face and its on-disk font URL.
String? _findFamily(String family) => using((arena) {
  const utf8Encoding = 0x08000100; // kCFStringEncodingUTF8
  const system = 2; // kCTFontUIFontSystem
  final name = _createString(
    nullptr,
    family.toNativeUtf8(allocator: arena),
    utf8Encoding,
  );
  if (name == nullptr) throw const TcodException('Cannot create font name.');
  arena.using(name, _release);
  // Match a family, not a PostScript face name. A missing family returns
  // null instead of silently substituting the UI font.
  final base = _systemFont(system, 0, nullptr);
  if (base == nullptr) return null;
  arena.using(base, _release);
  final font = _withFamily(base, 0, nullptr, name);
  if (font == nullptr) return null;
  arena.using(font, _release);

  final url = _copyAttribute(font, _urlKey);
  if (url == nullptr) return null;
  arena.using(url, _release);
  const capacity = 4096;
  final path = arena<Uint8>(capacity);
  if (_getPath(url, 1, path, capacity) == 0) {
    throw TcodException('Cannot read the Core Text file URL for "$family".');
  }
  return path.cast<Utf8>().toDartString();
});
