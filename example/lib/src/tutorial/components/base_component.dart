import '../engine.dart';
import '../entity.dart';
import '../game_map.dart';

abstract base class BaseComponent {
  late Entity parent;

  GameMap get gameMap => parent.gameMap;

  Engine get engine => gameMap.engine;
}
