import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/damage_marks.dart';
import 'package:front/features/game/presentation/flame/damage_painter.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/flame/nickname_painter.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

/// Объекты последнего снимка: лутбоксы, танки (корпус по направлению движения,
/// башня — по направлению огня, гусеницы), снаряды, метки попаданий и ники.
/// Свой танк — зелёный, чужие — красные; неуязвимый мигает, отключившийся притушен.
class EntitiesComponent extends Component {
  final BattleView view;

  /// Ник участников по profileId.
  final ParticipantProfiles profiles;

  /// Текущий зум камеры: ник и метки урона — постоянного размера на экране.
  final double Function() zoom;

  double _time = 0;

  EntitiesComponent(this.view, {required this.profiles, required this.zoom}) : super(priority: 1);

  static const double _c = WorldScale.cell;

  final _damageMarks = DamageMarks();
  final _damagePainter = DamagePainter();
  final _nicknamePainter = NicknamePainter();
  final _lootArt = LootArt();

  static const _myNickname = GamePalette.playerLight;
  static const _nickname = Color(0xE6FFFFFF);
  static const _disconnectedNickname = Color(0x73FFFFFF);

  final _tread = Paint()..color = GamePalette.tread;
  final _treadLink = Paint()
    ..color = const Color(0xFF3A4046)
    ..strokeWidth = 2;
  final _myShot = Paint()..color = GamePalette.playerShot;
  final _enemyShot = Paint()..color = GamePalette.enemyShot;

  @override
  void update(double dt) => _time += dt;

  Offset _at(Vec2 cells) => Offset(cells.x * _c, cells.y * _c);

  @override
  void render(Canvas canvas) {
    final state = view.value;
    if (state == null) return;
    final now = DateTime.now();
    _damageMarks.observe(state, now);

    for (final pickup in state.pickups) {
      _lootArt.paint(canvas, _at(pickup.position), pickup.radius * _c, pickup, _time);
    }

    for (final p in state.participants) {
      if (!p.isActive || p.profileId == view.myId) continue;
      _renderTank(canvas, p, now, mine: false);
    }

    final me = view.me;
    if (me != null && me.isActive) _renderTank(canvas, me, now, mine: true);

    for (final p in state.projectiles) {
      final center = _at(view.extrapolate(p.position, p.velocity, now, key: p.id));
      final r = math.max(p.radius * _c, 3.0);
      canvas.drawRect(Rect.fromCenter(center: center, width: r * 2, height: r * 2),
          p.ownerId == view.myId ? _myShot : _enemyShot);
    }

    for (final mark in _damageMarks.active(now)) {
      final p = state.participant(mark.profileId);
      if (p == null) continue;
      final center = _at(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      _damagePainter.paint(canvas, center, p.size * _c / 2, mark.amount, mark.progress(now), 0, zoom());
    }
  }

  /// Танк в [p]: гусеницы вдоль корпуса, корпус, башня и ствол по направлению огня, ник над танком.
  void _renderTank(Canvas canvas, BattleParticipant p, DateTime now, {required bool mine}) {
    final center = _at(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
    final half = p.size * _c / 2;
    final blink = p.isInvulnerable(now) && (_time * 12).floor().isEven;
    final alpha = (p.connected ? 1.0 : 0.45) * (blink ? 0.35 : 1.0);
    final body = Paint()..color = (mine ? GamePalette.player : GamePalette.enemy).withValues(alpha: alpha);
    final light = Paint()..color = (mine ? GamePalette.playerLight : GamePalette.enemyLight).withValues(alpha: alpha);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(_angle(p.hull));

    // Корпус «носом вверх» (−y), повёрнут по направлению движения.
    final treadWidth = half * 0.42;
    final rollOffset = p.moving ? (_time * p.speed * _c) % 6 : 0.0;
    for (final side in [-1.0, 1.0]) {
      final tread = Rect.fromLTWH(side < 0 ? -half : half - treadWidth, -half, treadWidth, half * 2);
      canvas.drawRRect(RRect.fromRectAndRadius(tread, const Radius.circular(3)), _tread);
      for (var y = -half + rollOffset; y < half; y += 6) {
        canvas.drawLine(Offset(tread.left + 1, y), Offset(tread.right - 1, y), _treadLink);
      }
    }
    final hull = Rect.fromLTRB(-half + treadWidth * 0.8, -half * 0.8, half - treadWidth * 0.8, half * 0.85);
    canvas.drawRRect(RRect.fromRectAndRadius(hull, const Radius.circular(4)), body);
    canvas.restore();

    // Башня и ствол — по направлению огня.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(_angle(p.turret));
    canvas.drawRect(Rect.fromLTWH(-half * 0.12, -half * 1.05, half * 0.24, half * 0.95), light);
    canvas.drawCircle(Offset.zero, half * 0.42, light);
    canvas.drawCircle(Offset.zero, half * 0.3, body);
    canvas.restore();

    _nicknamePainter.paint(
      canvas,
      profiles.nicknameOf(p.profileId),
      center,
      half,
      0,
      zoom(),
      mine ? _myNickname : (p.connected ? _nickname : _disconnectedNickname),
    );
  }

  /// Поворот рисунка «носом вверх» в сторону [d].
  static double _angle(Direction d) => switch (d) {
    Direction.right => math.pi / 2,
    Direction.down => math.pi,
    Direction.left => -math.pi / 2,
    _ => 0,
  };
}
