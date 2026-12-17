import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/presentation/keyboard_bindings.dart';

void main() {
  const w = LogicalKeyboardKey.keyW;
  const a = LogicalKeyboardKey.keyA;
  const s = LogicalKeyboardKey.keyS;
  const d = LogicalKeyboardKey.keyD;

  test('WASD — движение в 4 стороны', () {
    expect(KeyboardBindings.move({w}, pressed: w), Direction.up);
    expect(KeyboardBindings.move({d}, pressed: d), Direction.right);
    expect(KeyboardBindings.move({s}, pressed: s), Direction.down);
    expect(KeyboardBindings.move({a}, pressed: a), Direction.left);
    expect(KeyboardBindings.move({}), Direction.none);
  });

  test('последняя нажатая клавиша важнее; её отпустили — оставшаяся', () {
    var current = KeyboardBindings.move({w}, pressed: w);
    current = KeyboardBindings.move({w, d}, pressed: d, current: current);
    expect(current, Direction.right);

    // Повтор клавиши W (нажата раньше) не перебивает текущее, пока D нажата.
    current = KeyboardBindings.move({w, d}, current: current);
    expect(current, Direction.right);

    current = KeyboardBindings.move({w}, current: current);
    expect(current, Direction.up);
  });

  test('стрелки — огонь в 4 стороны; отпущены — огня нет', () {
    expect(KeyboardBindings.fire({LogicalKeyboardKey.arrowLeft}, pressed: LogicalKeyboardKey.arrowLeft), Direction.left);
    expect(KeyboardBindings.fire({LogicalKeyboardKey.arrowUp}, current: Direction.up), Direction.up);
    expect(KeyboardBindings.fire({}, current: Direction.up), Direction.none);
  });

  test('WASD не стреляет, стрелки не двигают', () {
    expect(KeyboardBindings.fire({w}, pressed: w), Direction.none);
    expect(KeyboardBindings.move({LogicalKeyboardKey.arrowUp}, pressed: LogicalKeyboardKey.arrowUp), Direction.none);
  });

  test('Tab — рейтинг', () {
    expect(KeyboardBindings.action(LogicalKeyboardKey.tab), GameKeyAction.toggleRating);
    expect(KeyboardBindings.action(LogicalKeyboardKey.space), isNull);
  });
}
