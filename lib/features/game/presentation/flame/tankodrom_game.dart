import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

/// Flame-хост арены: рисует последний снимок битвы. Камера следует за своим
/// танком и не вращается — север всегда сверху. Карта больше экрана: по
/// короткой стороне видно [visibleCells] клеток. Мир не симулирует — только
/// отображает состояние от сервера.
class TankodromGame extends FlameGame {
  final BattleView view;

  /// Ники участников, которые рисуются над танками.
  final ParticipantProfiles profiles;

  /// Сколько клеток помещается по короткой стороне экрана.
  static const double visibleCells = 14;

  late final PositionComponent _cameraAnchor;

  TankodromGame({required this.view, required this.profiles});

  @override
  Color backgroundColor() => GamePalette.background;

  @override
  Future<void> onLoad() async {
    _cameraAnchor = PositionComponent();
    world.addAll([
      ArenaComponent(view: view),
      EntitiesComponent(view, profiles: profiles, zoom: () => camera.viewfinder.zoom),
      _cameraAnchor,
    ]);
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(_cameraAnchor, snap: true);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final shortest = math.min(size.x, size.y);
    if (shortest > 0) {
      camera.viewfinder.zoom = shortest / (visibleCells * WorldScale.cell);
    }
  }

  @override
  void update(double dt) {
    final me = view.me;
    final state = view.value;
    if (me != null) {
      final p = view.extrapolate(me.position, me.velocity, DateTime.now(), key: me.profileId);
      _cameraAnchor.position.setValues(p.x * WorldScale.cell, p.y * WorldScale.cell);
    } else if (state != null && state.mapWidth > 0) {
      _cameraAnchor.position.setValues(state.mapWidth * WorldScale.cell / 2, state.mapHeight * WorldScale.cell / 2);
    }
    super.update(dt);
  }
}
