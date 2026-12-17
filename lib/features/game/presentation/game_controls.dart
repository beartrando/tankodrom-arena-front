import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Состояние ввода: экранные контролы и клавиатура пишут, отправитель намерений читает.
///
/// Камера не вращается, поэтому стороны экрана — стороны мира (вверх — север).
///  - Левый стик — движение в 4 стороны: по большей оси отклонения; в мёртвой
///    зоне [moveDeadZone] — стоять.
///  - Правый тачпад — огонь, пока палец на нём: в сторону отклонения пальца
///    от точки касания; без заметного отклонения ([fireDeadZone]) — куда смотрит
///    башня ([turret]). Палец отпущен — огня нет.
///  - Клавиатура: направления движения и огня ([keyboardMove], [keyboardFire]).
class GameControls {
  /// Отклонение левого стика меньше этого — стоять.
  static const double moveDeadZone = 0.25;

  /// Отклонение пальца на тачпаде огня меньше этого — огонь по башне.
  static const double fireDeadZone = 0.3;

  /// Монотонные часы, мс (в тестах подменяются).
  final int Function() _nowMs;

  GameControls({int Function()? nowMs}) : _nowMs = nowMs ?? (() => _clock.elapsedMilliseconds);

  /// Куда сейчас смотрит башня своего танка (по снимку).
  Direction Function() turret = () => Direction.up;

  Direction _stick = Direction.none;

  /// Отклонение на тачпаде огня; null — палец не на тачпаде.
  Vec2? _pad;
  Direction _keyboardMove = Direction.none;
  Direction _keyboardFire = Direction.none;

  /// Монотонные часы для задержки ввода, мс.
  static final Stopwatch _clock = Stopwatch()..start();

  /// Когда начался ввод, ещё не ушедший в пакет (мс по [_clock]); null — такого нет.
  int? _inputStartedAt;

  bool get _idle =>
      _stick == Direction.none && _pad == null && _keyboardMove == Direction.none && _keyboardFire == Direction.none;

  void _set(bool active, void Function() assign) {
    if (_idle && active) _inputStartedAt ??= _nowMs();
    assign();
  }

  /// Задержка от начала ввода до отправки пакета, мс; забирает
  /// отметку. null — с прошлой отправки нового ввода не было.
  int? takeInputLatencyMs() {
    final startedAt = _inputStartedAt;
    _inputStartedAt = null;
    return startedAt == null ? null : _nowMs() - startedAt;
  }

  /// Левый стик, экранные оси (x вправо, y вниз), длина ≤ 1.
  set leftStick(Vec2 v) {
    final d = Direction.of(v, deadZone: moveDeadZone);
    _set(d != Direction.none, () => _stick = d);
  }

  /// Тачпад огня: отклонение пальца (экранные оси, длина ≤ 1); null — палец отпущен.
  set firePad(Vec2? v) => _set(v != null, () => _pad = v);

  set keyboardMove(Direction d) => _set(d != Direction.none, () => _keyboardMove = d);

  set keyboardFire(Direction d) => _set(d != Direction.none, () => _keyboardFire = d);

  /// Куда стрелять с тачпада сейчас; none — палец отпущен.
  Direction get _padFire {
    final pad = _pad;
    if (pad == null) return Direction.none;
    final d = Direction.of(pad, deadZone: fireDeadZone);
    return d == Direction.none ? turret() : d;
  }

  /// Намерение на ближайший срок: экранные контролы важнее клавиатуры.
  BattleIntent takeIntent() {
    final fire = _padFire;
    return BattleIntent(
      move: _stick != Direction.none ? _stick : _keyboardMove,
      fire: fire != Direction.none ? fire : _keyboardFire,
    );
  }

  /// Клавиатура больше не доставляет события (фокус ушёл с экрана битвы, окно
  /// свернули): отпускание клавиш не придёт — движение и огонь с клавиатуры
  /// сбрасываются, иначе игрок продолжал бы ехать сам. Экранные контролы не трогаются.
  void releaseKeyboard() {
    _keyboardMove = Direction.none;
    _keyboardFire = Direction.none;
  }

  void reset() {
    _stick = Direction.none;
    _pad = null;
    _keyboardMove = Direction.none;
    _keyboardFire = Direction.none;
    _inputStartedAt = null;
  }
}
