import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/game_controls.dart';

void main() {
  late GameControls controls;

  setUp(() => controls = GameControls(nowMs: () => 0));

  group('левый стик — движение в 4 стороны', () {
    test('по большей оси отклонения', () {
      controls.leftStick = const Vec2(0.9, -0.3);
      expect(controls.takeIntent().move, Direction.right);

      controls.leftStick = const Vec2(-0.2, -0.8);
      expect(controls.takeIntent().move, Direction.up);

      controls.leftStick = const Vec2(0.1, 0.7);
      expect(controls.takeIntent().move, Direction.down);

      controls.leftStick = const Vec2(-0.6, 0.5);
      expect(controls.takeIntent().move, Direction.left);
    });

    test('в мёртвой зоне — стоять', () {
      controls.leftStick = const Vec2(0.1, 0.1);
      expect(controls.takeIntent().isIdle, isTrue);
    });
  });

  group('тачпад огня', () {
    test('палец не на тачпаде — огня нет', () {
      expect(controls.takeIntent().fire, Direction.none);
    });

    test('палец без отклонения — огонь по башне', () {
      controls.turret = () => Direction.left;
      controls.firePad = Vec2.zero;
      expect(controls.takeIntent(), const BattleIntent(fire: Direction.left));
    });

    test('отклонение пальца — огонь в его сторону; отпущен — огня нет', () {
      controls.firePad = const Vec2(0.1, 0.9);
      expect(controls.takeIntent().fire, Direction.down);

      controls.firePad = null;
      expect(controls.takeIntent().fire, Direction.none);
    });

    test('можно ехать и стрелять одновременно в разные стороны', () {
      controls.leftStick = const Vec2(1, 0);
      controls.firePad = const Vec2(0, -1);
      expect(controls.takeIntent(), const BattleIntent(move: Direction.right, fire: Direction.up));
    });
  });

  group('клавиатура', () {
    test('экранные контролы важнее клавиатуры', () {
      controls.keyboardMove = Direction.up;
      controls.keyboardFire = Direction.left;
      expect(controls.takeIntent(), const BattleIntent(move: Direction.up, fire: Direction.left));

      controls.leftStick = const Vec2(0, 1);
      controls.firePad = const Vec2(1, 0);
      expect(controls.takeIntent(), const BattleIntent(move: Direction.down, fire: Direction.right));
    });

    test('releaseKeyboard сбрасывает только клавиатуру', () {
      controls.keyboardMove = Direction.up;
      controls.firePad = const Vec2(1, 0);
      controls.releaseKeyboard();
      expect(controls.takeIntent(), const BattleIntent(fire: Direction.right));
    });
  });

  test('reset — всё отпущено', () {
    controls.leftStick = const Vec2(1, 0);
    controls.firePad = const Vec2(1, 0);
    controls.keyboardFire = Direction.up;
    controls.reset();
    expect(controls.takeIntent().isIdle, isTrue);
  });

  test('задержка ввода: от начала ввода после покоя до отправки', () {
    var now = 100;
    final c = GameControls(nowMs: () => now);

    c.leftStick = const Vec2(1, 0);
    now = 130;
    expect(c.takeInputLatencyMs(), 30);
    expect(c.takeInputLatencyMs(), isNull);
  });
}
