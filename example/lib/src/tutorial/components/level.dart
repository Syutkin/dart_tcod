import '../entity.dart';
import 'base_component.dart';

final class Level extends BaseComponent {
  Level({
    this.currentLevel = 1,
    this.currentXp = 0,
    this.levelUpBase = 0,
    this.levelUpFactor = 150,
    this.xpGiven = 0,
  });

  int currentLevel;
  int currentXp;
  int levelUpBase;
  int levelUpFactor;
  int xpGiven;

  int get experienceToNextLevel {
    return levelUpBase + currentLevel * levelUpFactor;
  }

  bool get requiresLevelUp {
    return currentXp > experienceToNextLevel;
  }

  void addXp(int xp) {
    if (xp == 0 || levelUpBase == 0) {
      return;
    }

    currentXp += xp;
    engine.messageLog.addMessage('You gain $xp experience points.');

    if (requiresLevelUp) {
      engine.messageLog.addMessage('You advance to level ${currentLevel + 1}!');
    }
  }

  void increaseLevel() {
    currentXp -= experienceToNextLevel;
    currentLevel += 1;
  }

  void increaseMaxHp({int amount = 20}) {
    final actor = parent as Actor;
    actor.fighter.maxHp += amount;
    actor.fighter.hp += amount;
    engine.messageLog.addMessage('Your health improves!');
    increaseLevel();
  }

  void increasePower({int amount = 1}) {
    (parent as Actor).fighter.basePower += amount;
    engine.messageLog.addMessage('You feel stronger!');
    increaseLevel();
  }

  void increaseDefense({int amount = 1}) {
    (parent as Actor).fighter.baseDefense += amount;
    engine.messageLog.addMessage('Your movements are getting swifter!');
    increaseLevel();
  }

  Level copy() {
    return Level(
      currentLevel: currentLevel,
      currentXp: currentXp,
      levelUpBase: levelUpBase,
      levelUpFactor: levelUpFactor,
      xpGiven: xpGiven,
    );
  }
}
