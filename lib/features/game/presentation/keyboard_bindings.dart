import 'package:flutter/services.dart';
import 'package:front/features/game/domain/direction.dart';

/// Дискретные действия с клавиатуры на экране битвы.
enum GameKeyAction {
  /// Показать / скрыть рейтинг.
  toggleRating,
}

/// Раскладка клавиатуры для десктопа и веба.
///
/// | Клавиши   | Действие                                              |
/// |-----------|-------------------------------------------------------|
/// | WASD      | движение в 4 стороны (как левый стик)                 |
/// | стрелки   | огонь в 4 стороны, пока клавиша нажата (как тачпад)   |
/// | Tab       | рейтинг                                               |
///
/// Нажато несколько клавиш одной группы — действует последняя нажатая; её
/// отпустили — та из оставшихся, что раньше по порядку (вверх, вправо, вниз, влево).
class KeyboardBindings {
  KeyboardBindings._();

  static final Map<LogicalKeyboardKey, GameKeyAction> _actions = {
    LogicalKeyboardKey.tab: GameKeyAction.toggleRating,
  };

  static final Map<LogicalKeyboardKey, Direction> moveKeys = {
    LogicalKeyboardKey.keyW: Direction.up,
    LogicalKeyboardKey.keyD: Direction.right,
    LogicalKeyboardKey.keyS: Direction.down,
    LogicalKeyboardKey.keyA: Direction.left,
  };

  static final Map<LogicalKeyboardKey, Direction> fireKeys = {
    LogicalKeyboardKey.arrowUp: Direction.up,
    LogicalKeyboardKey.arrowRight: Direction.right,
    LogicalKeyboardKey.arrowDown: Direction.down,
    LogicalKeyboardKey.arrowLeft: Direction.left,
  };

  /// Направление движения: [keys] — нажатые сейчас, [pressed] — только что нажатая
  /// (null — событие не нажатия), [current] — направление до события.
  static Direction move(Set<LogicalKeyboardKey> keys, {LogicalKeyboardKey? pressed, Direction current = Direction.none}) =>
      _pick(moveKeys, keys, pressed, current);

  /// Направление огня по стрелкам — по тем же правилам, что и [move].
  static Direction fire(Set<LogicalKeyboardKey> keys, {LogicalKeyboardKey? pressed, Direction current = Direction.none}) =>
      _pick(fireKeys, keys, pressed, current);

  static Direction _pick(
    Map<LogicalKeyboardKey, Direction> group,
    Set<LogicalKeyboardKey> keys,
    LogicalKeyboardKey? pressed,
    Direction current,
  ) {
    if (pressed != null && group.containsKey(pressed)) return group[pressed]!;

    final held = [for (final e in group.entries) if (keys.contains(e.key)) e.value];
    if (held.contains(current)) return current;
    return held.isEmpty ? Direction.none : held.first;
  }

  /// Действие для нажатой клавиши или null.
  static GameKeyAction? action(LogicalKeyboardKey key) => _actions[key];
}
