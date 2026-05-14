import 'package:dart_tcod/dart_tcod.dart';

import 'color.dart' as color;
import 'engine.dart';
import 'game_map.dart';

String getNamesAtLocation(int x, int y, GameMap gameMap) {
  if (!gameMap.inBounds(x, y) || !gameMap.visible[x][y]) {
    return '';
  }

  final names = gameMap.entities
      .where((entity) => entity.x == x && entity.y == y)
      .map((entity) => entity.name)
      .join(', ');

  if (names.isEmpty) {
    return '';
  }
  return names[0].toUpperCase() + names.substring(1);
}

void renderBar(
  TcodConsole console, {
  required int currentValue,
  required int maximumValue,
  required int totalWidth,
  required int y,
}) {
  final barWidth = (currentValue / maximumValue * totalWidth).floor();

  console.drawRect(
    0,
    y,
    totalWidth,
    1,
    codePoint: 1,
    background: color.barEmpty,
  );

  if (barWidth > 0) {
    console.drawRect(
      0,
      y,
      barWidth,
      1,
      codePoint: 1,
      background: color.barFilled,
    );
  }

  console.print(
    1,
    y,
    'HP: $currentValue/$maximumValue',
    foreground: color.barText,
  );
}

void renderDungeonLevel(
  TcodConsole console, {
  required int dungeonLevel,
  required ({int x, int y}) location,
}) {
  console.print(location.x, location.y, 'Dungeon level: $dungeonLevel');
}

void renderPlayerPortrait(
  TcodConsole console, {
  required int x,
  required int y,
}) {
  console.drawSemigraphics(x, y, const [
    [
      TcodColor(r: 25, g: 20, b: 18),
      TcodColor(r: 238, g: 188, b: 120),
      TcodColor(r: 238, g: 188, b: 120),
      TcodColor(r: 62, g: 78, b: 142),
    ],
    [
      TcodColor(r: 238, g: 188, b: 120),
      TcodColor(r: 255, g: 248, b: 220),
      TcodColor(r: 190, g: 48, b: 48),
      TcodColor(r: 44, g: 58, b: 118),
    ],
    [
      TcodColor(r: 238, g: 188, b: 120),
      TcodColor(r: 255, g: 248, b: 220),
      TcodColor(r: 190, g: 48, b: 48),
      TcodColor(r: 44, g: 58, b: 118),
    ],
    [
      TcodColor(r: 25, g: 20, b: 18),
      TcodColor(r: 238, g: 188, b: 120),
      TcodColor(r: 238, g: 188, b: 120),
      TcodColor(r: 62, g: 78, b: 142),
    ],
  ]);
}

void renderNamesAtMouseLocation(
  TcodConsole console, {
  required int x,
  required int y,
  required Engine engine,
}) {
  final (x: mouseX, y: mouseY) = engine.mouseLocation;
  final namesAtMouseLocation = getNamesAtLocation(
    mouseX,
    mouseY,
    engine.gameMap,
  );

  console.print(x, y, namesAtMouseLocation);
}
