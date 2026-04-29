import 'package:dart_tcod/dart_tcod.dart';

import '../color.dart' as color;
import '../entity.dart';
import '../render_order.dart';
import 'base_component.dart';

final class Fighter extends BaseComponent {
  Fighter({required int hp, required this.baseDefense, required this.basePower})
    : maxHp = hp,
      _hp = hp;

  int maxHp;
  int _hp;
  int baseDefense;
  int basePower;

  int get hp => _hp;

  Actor get actor => parent as Actor;

  int get defense {
    return baseDefense + defenseBonus;
  }

  int get power {
    return basePower + powerBonus;
  }

  int get defenseBonus {
    return actor.equipment.defenseBonus;
  }

  int get powerBonus {
    return actor.equipment.powerBonus;
  }

  set hp(int value) {
    _hp = value.clamp(0, maxHp);
    if (_hp == 0 && actor.isAlive) {
      die();
    }
  }

  Fighter copy() {
    return Fighter(hp: maxHp, baseDefense: baseDefense, basePower: basePower)
      .._hp = _hp;
  }

  int heal(int amount) {
    if (hp == maxHp) {
      return 0;
    }

    final newHpValue = (hp + amount).clamp(0, maxHp);
    final amountRecovered = newHpValue - hp;
    hp = newHpValue;

    return amountRecovered;
  }

  void takeDamage(int amount) {
    hp -= amount;
  }

  void die() {
    final String deathMessage;
    final TcodColor deathMessageColor;

    if (engine.player == actor) {
      deathMessage = 'You died!';
      deathMessageColor = color.playerDie;
    } else {
      deathMessage = '${actor.name} is dead!';
      deathMessageColor = color.enemyDie;
    }

    actor.char = '%';
    actor.color = const TcodColor(r: 191, g: 0, b: 0);
    actor.blocksMovement = false;
    actor.ai = null;
    actor.name = 'remains of ${actor.name}';
    actor.renderOrder = RenderOrder.corpse;

    engine.messageLog.addMessage(deathMessage, foreground: deathMessageColor);
    engine.player.level.addXp(actor.level.xpGiven);
  }
}
