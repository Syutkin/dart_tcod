import 'package:dart_tcod/dart_tcod.dart';

import '../color.dart' as color;
import '../render_order.dart';
import 'base_component.dart';

final class Fighter extends BaseComponent {
  Fighter({required int hp, required this.defense, required this.power})
    : maxHp = hp,
      _hp = hp;

  final int maxHp;
  int _hp;
  final int defense;
  final int power;

  int get hp => _hp;

  set hp(int value) {
    _hp = value.clamp(0, maxHp);
    if (_hp == 0 && entity.isAlive) {
      die();
    }
  }

  Fighter copy() {
    return Fighter(hp: maxHp, defense: defense, power: power).._hp = _hp;
  }

  void die() {
    final String deathMessage;
    final TcodColor deathMessageColor;

    if (engine.player == entity) {
      deathMessage = 'You died!';
      deathMessageColor = color.playerDie;
      engine.switchToGameOver();
    } else {
      deathMessage = '${entity.name} is dead!';
      deathMessageColor = color.enemyDie;
    }

    entity.char = '%';
    entity.color = const TcodColor(r: 191, g: 0, b: 0);
    entity.blocksMovement = false;
    entity.ai = null;
    entity.name = 'remains of ${entity.name}';
    entity.renderOrder = RenderOrder.corpse;

    engine.messageLog.addMessage(deathMessage, foreground: deathMessageColor);
  }
}
