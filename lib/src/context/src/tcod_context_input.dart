/// Public key modifier bitmasks exposed by the safe Dart event API.
abstract final class TcodKeyModifier {
  static const int none = 0x0000;
  static const int leftShift = 0x0001;
  static const int rightShift = 0x0002;
  static const int level5 = 0x0004;
  static const int leftCtrl = 0x0040;
  static const int rightCtrl = 0x0080;
  static const int leftAlt = 0x0100;
  static const int rightAlt = 0x0200;
  static const int leftGui = 0x0400;
  static const int rightGui = 0x0800;
  static const int numLock = 0x1000;
  static const int capsLock = 0x2000;
  static const int mode = 0x4000;
  static const int scrollLock = 0x8000;
  static const int shift = leftShift | rightShift;
  static const int ctrl = leftCtrl | rightCtrl;
  static const int alt = leftAlt | rightAlt;
  static const int gui = leftGui | rightGui;
}

/// Public mouse button values and pressed-state masks.
enum TcodMouseButton {
  left(1, 1 << 0),
  middle(2, 1 << 1),
  right(3, 1 << 2),
  x1(4, 1 << 3),
  x2(5, 1 << 4);

  const TcodMouseButton(this.value, this.mask);

  final int value;
  final int mask;

  static final Map<int, TcodMouseButton> _byValue = {
    for (final button in values) button.value: button,
  };

  /// Return the mouse button matching [value], or `null` if it is unknown.
  static TcodMouseButton? fromValue(int value) => _byValue[value];
}

/// Immutable snapshot of the currently pressed keyboard scancodes.
final class TcodKeyboardState {
  /// Create a keyboard state snapshot from pressed SDL scancode values.
  TcodKeyboardState({Iterable<int> pressedScancodes = const <int>[]})
    : _pressedScancodes = List<int>.unmodifiable(
        _normalizeScancodes(pressedScancodes),
      ) {
    _pressedScancodeSet = Set<int>.unmodifiable(_pressedScancodes);
  }

  final List<int> _pressedScancodes;
  late final Set<int> _pressedScancodeSet;

  /// Pressed SDL scancode values in ascending order.
  List<int> get pressedScancodes => _pressedScancodes;

  /// Return `true` if [scancode] is currently pressed.
  bool isPressed(TcodScancode scancode) => isScancodePressed(scancode.value);

  /// Return `true` if raw SDL [scancode] is currently pressed.
  bool isScancodePressed(int scancode) =>
      _pressedScancodeSet.contains(scancode);

  @override
  bool operator ==(Object other) {
    return other is TcodKeyboardState &&
        _listEquals(other._pressedScancodes, _pressedScancodes);
  }

  @override
  int get hashCode =>
      Object.hash(TcodKeyboardState, Object.hashAll(_pressedScancodes));

  @override
  String toString() {
    return 'TcodKeyboardState(pressedScancodes: $_pressedScancodes)';
  }
}

/// Immutable snapshot of the current keyboard modifier bitmask.
final class TcodModifierState {
  /// Create a modifier state snapshot from SDL modifier [modifiers].
  const TcodModifierState({required this.modifiers});

  final int modifiers;

  /// Return `true` if [modifierMask] is present in this snapshot.
  bool hasModifier(int modifierMask) => (modifiers & modifierMask) != 0;

  /// Return `true` if either Shift modifier bit is set.
  bool get hasShift => hasModifier(TcodKeyModifier.shift);

  /// Return `true` if either Control modifier bit is set.
  bool get hasCtrl => hasModifier(TcodKeyModifier.ctrl);

  /// Return `true` if either Alt modifier bit is set.
  bool get hasAlt => hasModifier(TcodKeyModifier.alt);

  /// Return `true` if either GUI modifier bit is set.
  bool get hasGui => hasModifier(TcodKeyModifier.gui);

  @override
  bool operator ==(Object other) {
    return other is TcodModifierState && other.modifiers == modifiers;
  }

  @override
  int get hashCode => Object.hash(TcodModifierState, modifiers);

  @override
  String toString() => 'TcodModifierState(modifiers: $modifiers)';
}

/// Immutable snapshot of the current mouse state in context tile coordinates.
final class TcodMouseState {
  /// Create a mouse state snapshot.
  const TcodMouseState({
    required this.timestamp,
    int? timestampNs,
    this.windowId = 0,
    this.which = 0,
    required this.x,
    required this.y,
    required this.state,
  }) : _timestampNs = timestampNs;

  final Duration timestamp;
  final int? _timestampNs;
  final int windowId;
  final int which;
  final double x;
  final double y;
  final int state;

  int get timestampNs => _timestampNs ?? timestamp.inMicroseconds * 1000;

  ({double x, double y}) get position => (x: x, y: y);

  ({int x, int y}) get integerPosition => (x: x.toInt(), y: y.toInt());

  /// Return `true` if [button] is currently pressed.
  bool hasButton(TcodMouseButton button) => (state & button.mask) != 0;

  /// Return `true` if the left mouse button is currently pressed.
  bool get isLeftButtonDown => hasButton(TcodMouseButton.left);

  /// Return `true` if the middle mouse button is currently pressed.
  bool get isMiddleButtonDown => hasButton(TcodMouseButton.middle);

  /// Return `true` if the right mouse button is currently pressed.
  bool get isRightButtonDown => hasButton(TcodMouseButton.right);

  @override
  bool operator ==(Object other) {
    return other is TcodMouseState &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.windowId == windowId &&
        other.which == which &&
        other.x == x &&
        other.y == y &&
        other.state == state;
  }

  @override
  int get hashCode => Object.hash(
    TcodMouseState,
    timestamp,
    timestampNs,
    windowId,
    which,
    x,
    y,
    state,
  );

  @override
  String toString() {
    return 'TcodMouseState('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'windowId: $windowId, '
        'which: $which, '
        'x: $x, '
        'y: $y, '
        'state: $state'
        ')';
  }
}

/// Public mirror of the current SDL scancode surface used by the package.
enum TcodScancode {
  unknown(0),
  a(4),
  b(5),
  c(6),
  d(7),
  e(8),
  f(9),
  g(10),
  h(11),
  i(12),
  j(13),
  k(14),
  l(15),
  m(16),
  n(17),
  o(18),
  p(19),
  q(20),
  r(21),
  s(22),
  t(23),
  u(24),
  v(25),
  w(26),
  x(27),
  y(28),
  z(29),
  digit1(30),
  digit2(31),
  digit3(32),
  digit4(33),
  digit5(34),
  digit6(35),
  digit7(36),
  digit8(37),
  digit9(38),
  digit0(39),
  returnKey(40),
  escape(41),
  backspace(42),
  tab(43),
  space(44),
  minus(45),
  equals(46),
  leftBracket(47),
  rightBracket(48),
  backslash(49),
  nonUsHash(50),
  semicolon(51),
  apostrophe(52),
  grave(53),
  comma(54),
  period(55),
  slash(56),
  capsLock(57),
  f1(58),
  f2(59),
  f3(60),
  f4(61),
  f5(62),
  f6(63),
  f7(64),
  f8(65),
  f9(66),
  f10(67),
  f11(68),
  f12(69),
  printScreen(70),
  scrollLock(71),
  pause(72),
  insert(73),
  home(74),
  pageUp(75),
  delete(76),
  end(77),
  pageDown(78),
  right(79),
  left(80),
  down(81),
  up(82),
  numLockClear(83),
  keypadDivide(84),
  keypadMultiply(85),
  keypadMinus(86),
  keypadPlus(87),
  keypadEnter(88),
  keypad1(89),
  keypad2(90),
  keypad3(91),
  keypad4(92),
  keypad5(93),
  keypad6(94),
  keypad7(95),
  keypad8(96),
  keypad9(97),
  keypad0(98),
  keypadPeriod(99),
  nonUsBackslash(100),
  application(101),
  power(102),
  keypadEquals(103),
  f13(104),
  f14(105),
  f15(106),
  f16(107),
  f17(108),
  f18(109),
  f19(110),
  f20(111),
  f21(112),
  f22(113),
  f23(114),
  f24(115),
  execute(116),
  help(117),
  menu(118),
  select(119),
  stop(120),
  again(121),
  undo(122),
  cut(123),
  copy(124),
  paste(125),
  find(126),
  mute(127),
  volumeUp(128),
  volumeDown(129),
  keypadComma(133),
  keypadEqualsAs400(134),
  international1(135),
  international2(136),
  international3(137),
  international4(138),
  international5(139),
  international6(140),
  international7(141),
  international8(142),
  international9(143),
  lang1(144),
  lang2(145),
  lang3(146),
  lang4(147),
  lang5(148),
  lang6(149),
  lang7(150),
  lang8(151),
  lang9(152),
  altErase(153),
  sysReq(154),
  cancel(155),
  clear(156),
  prior(157),
  return2(158),
  separator(159),
  out(160),
  oper(161),
  clearAgain(162),
  crSel(163),
  exSel(164),
  front(165),
  keypad00(176),
  keypad000(177),
  thousandsSeparator(178),
  decimalSeparator(179),
  currencyUnit(180),
  currencySubUnit(181),
  keypadLeftParen(182),
  keypadRightParen(183),
  keypadLeftBrace(184),
  keypadRightBrace(185),
  keypadTab(186),
  keypadBackspace(187),
  keypadA(188),
  keypadB(189),
  keypadC(190),
  keypadD(191),
  keypadE(192),
  keypadF(193),
  keypadXor(194),
  keypadPower(195),
  keypadPercent(196),
  keypadLess(197),
  keypadGreater(198),
  keypadAmpersand(199),
  keypadDoubleAmpersand(200),
  keypadVerticalBar(201),
  keypadDoubleVerticalBar(202),
  keypadColon(203),
  keypadHash(204),
  keypadSpace(205),
  keypadAt(206),
  keypadExclam(207),
  keypadMemStore(208),
  keypadMemRecall(209),
  keypadMemClear(210),
  keypadMemAdd(211),
  keypadMemSubtract(212),
  keypadMemMultiply(213),
  keypadMemDivide(214),
  keypadPlusMinus(215),
  keypadClear(216),
  keypadClearEntry(217),
  keypadBinary(218),
  keypadOctal(219),
  keypadDecimal(220),
  keypadHexadecimal(221),
  lCtrl(224),
  lShift(225),
  lAlt(226),
  lGui(227),
  rCtrl(228),
  rShift(229),
  rAlt(230),
  rGui(231),
  mode(257),
  sleep(258),
  wake(259),
  channelIncrement(260),
  channelDecrement(261),
  mediaPlay(262),
  mediaPause(263),
  mediaRecord(264),
  mediaFastForward(265),
  mediaRewind(266),
  mediaNextTrack(267),
  mediaPreviousTrack(268),
  mediaStop(269),
  mediaEject(270),
  mediaPlayPause(271),
  mediaSelect(272),
  acNew(273),
  acOpen(274),
  acClose(275),
  acExit(276),
  acSave(277),
  acPrint(278),
  acProperties(279),
  acSearch(280),
  acHome(281),
  acBack(282),
  acForward(283),
  acStop(284),
  acRefresh(285),
  acBookmarks(286),
  softLeft(287),
  softRight(288),
  call(289),
  endCall(290),
  reserved(400),
  count(512);

  const TcodScancode(this.value);

  final int value;

  static final Map<int, TcodScancode> _byValue = {
    for (final scancode in values) scancode.value: scancode,
  };

  /// Return the scancode matching [value], or `null` if it is unknown.
  static TcodScancode? fromValue(int value) => _byValue[value];
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }
  return true;
}

List<int> _normalizeScancodes(Iterable<int> scancodes) {
  return (Set<int>.of(scancodes).toList()..sort());
}
