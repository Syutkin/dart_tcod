import '../engine.dart';
import '../entity.dart';

abstract base class BaseComponent {
  late Actor entity;

  Engine get engine => entity.gameMap.engine;
}
