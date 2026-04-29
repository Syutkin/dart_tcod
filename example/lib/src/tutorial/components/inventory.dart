import '../entity.dart';
import '../game_map.dart';
import 'base_component.dart';

final class Inventory extends BaseComponent implements EntityParent {
  Inventory({required this.capacity});

  final int capacity;
  final items = <Item>[];

  Actor get actor => parent as Actor;

  @override
  GameMap get gameMap => actor.gameMap;

  Inventory copy() {
    return Inventory(capacity: capacity);
  }

  void drop(Item item) {
    items.remove(item);
    item.place(actor.x, actor.y, gameMap: gameMap);
    engine.messageLog.addMessage('You dropped the ${item.name}.');
  }
}
