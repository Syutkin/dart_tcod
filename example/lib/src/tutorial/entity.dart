import 'package:dart_tcod/dart_tcod.dart';

final class Entity {
  Entity({
    required this.x,
    required this.y,
    required this.char,
    required this.color,
  });

  int x;
  int y;
  final String char;
  final TcodColor color;

  void move({required int dx, required int dy}) {
    x += dx;
    y += dy;
  }
}
