import 'dart:math' as math;

import 'package:front/features/game/domain/battle_grid.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Стадия битвы. Битва стартует, когда набралось достаточно участников,
/// и дальше идёт, пока в ней есть активные участники.
enum BattleStatus { unknown, created, matched, ready, started, finished, cancelled, timeout }

/// Состояние участника.
enum ParticipantState { unknown, active, eliminated, left }

/// Бонус из лутбокса: сердце (+жизнь), снаряд (+снаряд в очереди),
/// арена шире / уже — сразу для всех.
enum BonusKind { unknown, heart, shell, arenaGrow, arenaShrink }

/// Редкость лутбокса.
enum Rarity { unknown, common, rare, epic }

/// Танк участника по последнему снимку сервера. Координаты — в клетках карты,
/// position — центр танка.
class BattleParticipant {
  final String profileId;
  final ParticipantState state;
  final bool connected;
  final Vec2 position;
  final int lives;
  final DateTime? invulnerableUntil;

  /// Номер последнего принятого сервером управляющего пакета этого участника
  /// (BattleMove.seq); 0 — не было. Для своего участника — подтверждение сигнала остановки.
  final int lastIntentSeq;

  /// Сторона танка, клетки.
  final double size;

  /// Куда смотрит корпус (последнее направление движения) и башня (последнее направление огня).
  final Direction hull;
  final Direction turret;

  /// Едет в сторону [hull] со скоростью [speed] клеток в секунду.
  final bool moving;
  final double speed;

  /// Снарядов осталось в очереди и в полной очереди.
  final int shells;
  final int burst;

  /// Когда очередь снова станет полной (сервер сдвигает срок с каждым выстрелом);
  /// null — очередь полна.
  final DateTime? reloadUntil;

  const BattleParticipant({
    required this.profileId,
    required this.state,
    required this.connected,
    required this.position,
    required this.lives,
    this.invulnerableUntil,
    this.lastIntentSeq = 0,
    this.size = 2,
    this.hull = Direction.up,
    this.turret = Direction.up,
    this.moving = false,
    this.speed = 0,
    this.shells = 0,
    this.burst = 0,
    this.reloadUntil,
  });

  /// Скорость на момент снимка, клеток в секунду.
  Vec2 get velocity => moving ? hull.vector * speed : Vec2.zero;

  bool get isActive => state == ParticipantState.active;

  bool isInvulnerable(DateTime now) => invulnerableUntil != null && now.isBefore(invulnerableUntil!);

  /// Очередь пуста и ещё не восстановилась — танк не стреляет.
  bool isReloading(DateTime now) => shells == 0 && reloadUntil != null && now.isBefore(reloadUntil!);
}

/// Летящий снаряд: позиция и скорость на момент снимка.
class BattleProjectile {
  final String id;
  final String ownerId;
  final Vec2 position;
  final Vec2 velocity;
  final double radius;
  final Direction direction;

  const BattleProjectile({
    required this.id,
    required this.ownerId,
    required this.position,
    required this.velocity,
    required this.radius,
    this.direction = Direction.none,
  });
}

/// Лутбокс на карте: подбирается наездом, бонус виден до подбора.
class BattlePickup {
  final String id;
  final Vec2 position;
  final double radius;
  final Rarity rarity;
  final BonusKind bonus;

  const BattlePickup({
    required this.id,
    required this.position,
    required this.radius,
    this.rarity = Rarity.common,
    this.bonus = BonusKind.unknown,
  });
}

/// Снимок битвы от сервера. Клиент его не изменяет и ничего в мире не рассчитывает:
/// он только отображает снимок и отправляет намерения.
class BattleState {
  final String id;
  final BattleStatus status;

  /// Размер карты, клетки (из сетки, без неё — из свойств битвы).
  final double mapWidth;
  final double mapHeight;
  final List<BattleParticipant> participants;
  final List<BattleProjectile> projectiles;
  final List<BattlePickup> pickups;

  /// Карта, собранная по снимкам битвы; null — ещё не пришла.
  final BattleGrid? grid;

  /// Когда снимок получен — подстраивает часы воспроизведения (BattleView).
  final DateTime receivedAt;

  /// Номер шага симуляции; 0 — снимок не с шага (ответ на команду).
  final int tick;

  /// Время мира на момент снимка, мс (сумма шагов на сервере); 0 — нет.
  final int worldTimeMs;

  /// Текущий радиус границы арены, клетки (арена сужается во время боя); 0 — неизвестен.
  final double arenaRadius;

  const BattleState({
    required this.id,
    required this.status,
    required this.mapWidth,
    required this.mapHeight,
    required this.participants,
    required this.projectiles,
    required this.pickups,
    required this.receivedAt,
    this.grid,
    this.tick = 0,
    this.worldTimeMs = 0,
    this.arenaRadius = 0,
  });

  /// Радиус круга, вписанного в карту, — граница в начале боя; 0 — карты нет.
  double get fullArenaRadius => math.min(mapWidth, mapHeight) / 2;

  /// Где сейчас граница: текущий радиус с сервера, без него — полный круг карты.
  double get wallRadius {
    final full = fullArenaRadius;
    return arenaRadius > 0 && arenaRadius < full ? arenaRadius : full;
  }

  bool get isStarted => status == BattleStatus.started;

  bool get isTerminal =>
      status == BattleStatus.finished || status == BattleStatus.cancelled || status == BattleStatus.timeout;

  BattleParticipant? participant(String profileId) {
    for (final p in participants) {
      if (p.profileId == profileId) return p;
    }
    return null;
  }

  int get activeCount => participants.where((p) => p.isActive).length;
}
