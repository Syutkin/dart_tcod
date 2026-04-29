import 'package:dart_tcod/dart_tcod.dart';

const white = TcodColor(r: 0xff, g: 0xff, b: 0xff);
const black = TcodColor(r: 0x00, g: 0x00, b: 0x00);
const red = TcodColor(r: 0xff, g: 0x00, b: 0x00);

const playerAtk = TcodColor(r: 0xe0, g: 0xe0, b: 0xe0);
const enemyAtk = TcodColor(r: 0xff, g: 0xc0, b: 0xc0);
const playerDie = TcodColor(r: 0xff, g: 0x30, b: 0x30);
const enemyDie = TcodColor(r: 0xff, g: 0xa0, b: 0x30);

const invalid = TcodColor(r: 0xff, g: 0xff, b: 0x00);
const impossible = TcodColor(r: 0x80, g: 0x80, b: 0x80);
const error = TcodColor(r: 0xff, g: 0x40, b: 0x40);

const welcomeText = TcodColor(r: 0x20, g: 0xa0, b: 0xff);
const healthRecovered = TcodColor(r: 0x00, g: 0xff, b: 0x00);
const needsTarget = TcodColor(r: 0x3f, g: 0xff, b: 0xff);
const statusEffectApplied = TcodColor(r: 0x3f, g: 0xff, b: 0x3f);
const descend = TcodColor(r: 0x9f, g: 0x3f, b: 0xff);

const barText = white;
const barFilled = TcodColor(r: 0x00, g: 0x60, b: 0x00);
const barEmpty = TcodColor(r: 0x40, g: 0x10, b: 0x10);

const menuTitle = TcodColor(r: 0xff, g: 0xff, b: 0x3f);
const menuText = white;
