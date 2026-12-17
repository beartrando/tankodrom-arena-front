import 'package:front/features/game/domain/vec2.dart';

/// Сторона в четыре направления. up — к y = 0 (север, верх экрана).
enum Direction {
  none(0, 0),
  up(0, -1),
  right(1, 0),
  down(0, 1),
  left(-1, 0);

  final int dx;
  final int dy;

  const Direction(this.dx, this.dy);

  Vec2 get vector => Vec2(dx.toDouble(), dy.toDouble());

  /// Сторона по отклонению [v] (экранные оси, y вниз) — по большей оси;
  /// короче [deadZone] — none.
  static Direction of(Vec2 v, {double deadZone = 0}) {
    if (v.length <= deadZone || v.lengthSquared < 1e-12) return Direction.none;
    if (v.x.abs() >= v.y.abs()) return v.x > 0 ? Direction.right : Direction.left;
    return v.y > 0 ? Direction.down : Direction.up;
  }
}
