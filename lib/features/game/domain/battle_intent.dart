import 'package:front/features/game/domain/direction.dart';

/// Управляющее намерение игрока на ближайший срок (сервер держит его 1 с).
/// Передаёт намерение, а не результат: результат рассчитывает сервер.
class BattleIntent {
  /// Левый стик: куда ехать; none — стоять.
  final Direction move;

  /// Правый тачпад: куда стрелять, пока палец на нём; none — не стрелять.
  final Direction fire;

  const BattleIntent({this.move = Direction.none, this.fire = Direction.none});

  /// Нет ввода. Пустое намерение отправляется только как сигнал остановки (IntentSender).
  bool get isIdle => move == Direction.none && fire == Direction.none;

  @override
  bool operator ==(Object other) => other is BattleIntent && other.move == move && other.fire == fire;

  @override
  int get hashCode => Object.hash(move, fire);

  @override
  String toString() => 'BattleIntent(move: ${move.name}, fire: ${fire.name})';
}
