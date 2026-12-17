import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_grid.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

/// Отрисовка мира на сетке: все виды клеток, граница, танки во всех
/// направлениях, снаряд и лутбоксы рисуются без ошибок.
void main() {
  test('арена и объекты рисуются по снимку на сетке', () {
    final grid = BattleGrid.merge(
      null,
      const GridUpdate(width: 26, height: 26, revision: 1, keyframe: true, cells: [
        GridCellUpdate(26 * 5 + 5, CellKind.brick, BrickSegment.full),
        GridCellUpdate(26 * 5 + 6, CellKind.brick, BrickSegment.topLeft | BrickSegment.bottomRight),
        GridCellUpdate(26 * 7 + 7, CellKind.metal, 0),
      ]),
    );

    final view = BattleView('me')
      ..value = BattleState(
        id: 'b',
        status: BattleStatus.started,
        mapWidth: 26,
        mapHeight: 26,
        grid: grid,
        arenaRadius: 11,
        participants: [
          for (final (i, d) in Direction.values.indexed)
            BattleParticipant(
              profileId: i == 0 ? 'me' : 'p$i',
              state: ParticipantState.active,
              connected: i != 2,
              position: Vec2(4.0 + i * 3, 13),
              lives: 3,
              hull: d,
              turret: d,
              moving: i.isEven,
              speed: 5,
              invulnerableUntil: i == 3 ? DateTime.now().add(const Duration(seconds: 5)) : null,
            ),
        ],
        projectiles: const [
          BattleProjectile(id: 's', ownerId: 'me', position: Vec2(10, 10), velocity: Vec2(0, -12), radius: 0.2),
        ],
        pickups: [
          for (final (i, bonus) in BonusKind.values.indexed)
            BattlePickup(id: 'l$i', position: Vec2(3.0 + i * 2, 20), radius: 0.75, bonus: bonus, rarity: Rarity.epic),
        ],
        receivedAt: DateTime.now(),
      );

    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    ArenaComponent(view: view).render(canvas);
    EntitiesComponent(view, profiles: ParticipantProfiles(), zoom: () => 1).render(canvas);

    expect(recorder.endRecording(), isNotNull);
  });
}
