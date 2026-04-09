import 'engine.dart';
import 'entity.dart';

abstract interface class Action {
  void perform(Engine engine, Entity entity);
}

final class ExitGame implements Exception {
  const ExitGame();
}

final class EscapeAction implements Action {
  const EscapeAction();

  @override
  void perform(Engine engine, Entity entity) {
    throw const ExitGame();
  }
}

final class MovementAction implements Action {
  const MovementAction(this.dx, this.dy);

  final int dx;
  final int dy;

  @override
  void perform(Engine engine, Entity entity) {
    final destinationX = entity.x + dx;
    final destinationY = entity.y + dy;

    if (!engine.gameMap.inBounds(destinationX, destinationY)) {
      return;
    }
    if (!engine.gameMap.tiles[destinationX][destinationY].walkable) {
      return;
    }

    entity.move(dx: dx, dy: dy);
  }
}
