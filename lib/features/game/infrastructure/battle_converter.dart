import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_grid.dart';
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';

/// proto ↔ клиентская модель битвы.
class BattleConverter {
  const BattleConverter._();

  static const _timestamp = TimestampConverter();

  /// Снимок арены. Карта собирается по снимкам: клетки снимка (ключевой кадр
  /// или изменения) ложатся на [previousGrid] — карту прошлого снимка этой битвы.
  /// Размер карты — из сетки, без неё — из свойств битвы.
  static BattleState fromProto(
    battle_proto.BattleObject battle, {
    BattleProperties? properties,
    DateTime? receivedAt,
    BattleGrid? previousGrid,
  }) {
    final received = receivedAt ?? DateTime.now();
    final grid = BattleGrid.merge(previousGrid, battle.hasGrid() ? gridUpdate(battle.grid) : null);

    return BattleState(
      id: battle.id,
      status: _status(battle.status),
      mapWidth: grid?.width.toDouble() ?? properties?.mapWidth ?? 0,
      mapHeight: grid?.height.toDouble() ?? properties?.mapHeight ?? 0,
      grid: grid,
      participants: [
        for (final p in battle.participants)
          BattleParticipant(
            profileId: p.profileId,
            state: _participantState(p.state),
            connected: p.connected,
            position: _vec(p.position),
            lives: p.lives,
            invulnerableUntil: p.hasInvulnerableUntil() ? _timestamp.from(p.invulnerableUntil) : null,
            lastIntentSeq: p.lastIntentSeq,
            size: p.size > 0 ? p.size : 2,
            hull: direction(p.hull, fallback: Direction.up),
            turret: direction(p.turret, fallback: direction(p.hull, fallback: Direction.up)),
            moving: p.moving,
            speed: p.speed,
            shells: p.shells,
            burst: p.burst,
            reloadUntil: p.hasReloadUntil() ? _timestamp.from(p.reloadUntil) : null,
          ),
      ],
      projectiles: [
        for (final p in battle.projectiles)
          BattleProjectile(
            id: p.id,
            ownerId: p.ownerId,
            position: _vec(p.position),
            velocity: _vec(p.velocity),
            radius: p.radius,
            direction: direction(p.direction),
          ),
      ],
      pickups: [
        for (final p in battle.pickups)
          BattlePickup(
            id: p.id,
            position: _vec(p.position),
            radius: p.radius,
            rarity: _rarity(p.rarity),
            bonus: _bonus(p.bonus),
          ),
      ],
      receivedAt: received,
      tick: battle.tick,
      worldTimeMs: battle.worldTimeMs,
      arenaRadius: battle.arenaRadius,
    );
  }

  /// Клетки сетки из снимка.
  static GridUpdate gridUpdate(battle_proto.BattleGrid grid) => GridUpdate(
    width: grid.width,
    height: grid.height,
    revision: grid.revision,
    keyframe: grid.keyframe,
    baseRevision: grid.baseRevision,
    cells: [
      for (final c in grid.cells) GridCellUpdate(c.index, _cellKind(c.kind), c.bricks),
    ],
  );

  static BattleProperties propertiesFromProto(battle_proto.BattleProperties properties) {
    return BattleProperties(
      id: properties.id,
      status: _status(properties.status),
      playerIds: List.unmodifiable(properties.playerIds),
      botIds: List.unmodifiable(properties.botIds),
      mapWidth: properties.hasMap() ? properties.map.width : 0,
      mapHeight: properties.hasMap() ? properties.map.height : 0,
      rating: List.unmodifiable(
        properties.rating.map(
          (row) => BattleRatingRow(
            profileId: row.profileId,
            hitsDealt: row.hitsDealt,
            hitsTaken: row.hitsTaken,
            eliminations: row.eliminations,
          ),
        ),
      ),
    );
  }

  static battle_proto.BattleIntent intentToProto(BattleIntent intent) {
    return battle_proto.BattleIntent()
      ..moveDirection = directionToProto(intent.move)
      ..fireDirection = directionToProto(intent.fire);
  }

  static battle_proto.Direction directionToProto(Direction direction) => switch (direction) {
    Direction.up => battle_proto.Direction.DIRECTION_UP,
    Direction.right => battle_proto.Direction.DIRECTION_RIGHT,
    Direction.down => battle_proto.Direction.DIRECTION_DOWN,
    Direction.left => battle_proto.Direction.DIRECTION_LEFT,
    Direction.none => battle_proto.Direction.DIRECTION_NONE,
  };

  static Direction direction(battle_proto.Direction direction, {Direction fallback = Direction.none}) =>
      switch (direction) {
        battle_proto.Direction.DIRECTION_UP => Direction.up,
        battle_proto.Direction.DIRECTION_RIGHT => Direction.right,
        battle_proto.Direction.DIRECTION_DOWN => Direction.down,
        battle_proto.Direction.DIRECTION_LEFT => Direction.left,
        _ => fallback,
      };

  static CellKind _cellKind(battle_proto.CellKind kind) => switch (kind) {
    battle_proto.CellKind.CELL_BRICK => CellKind.brick,
    battle_proto.CellKind.CELL_METAL => CellKind.metal,
    _ => CellKind.empty,
  };

  static BonusKind _bonus(battle_proto.BonusKind kind) => switch (kind) {
    battle_proto.BonusKind.BONUS_HEART => BonusKind.heart,
    battle_proto.BonusKind.BONUS_SHELL => BonusKind.shell,
    battle_proto.BonusKind.BONUS_ARENA_GROW => BonusKind.arenaGrow,
    battle_proto.BonusKind.BONUS_ARENA_SHRINK => BonusKind.arenaShrink,
    _ => BonusKind.unknown,
  };

  static Rarity _rarity(battle_proto.Rarity rarity) => switch (rarity) {
    battle_proto.Rarity.RARITY_COMMON => Rarity.common,
    battle_proto.Rarity.RARITY_RARE => Rarity.rare,
    battle_proto.Rarity.RARITY_EPIC => Rarity.epic,
    _ => Rarity.unknown,
  };

  static Vec2 _vec(battle_proto.Vec2 v) => Vec2(v.x, v.y);

  static BattleStatus _status(battle_proto.BattleStatus status) => switch (status) {
    battle_proto.BattleStatus.CREATED => BattleStatus.created,
    battle_proto.BattleStatus.MATCHED => BattleStatus.matched,
    battle_proto.BattleStatus.READY => BattleStatus.ready,
    battle_proto.BattleStatus.STARTED => BattleStatus.started,
    battle_proto.BattleStatus.FINISHED => BattleStatus.finished,
    battle_proto.BattleStatus.CANCELLED => BattleStatus.cancelled,
    battle_proto.BattleStatus.TIMEOUT => BattleStatus.timeout,
    _ => BattleStatus.unknown,
  };

  static ParticipantState _participantState(battle_proto.ParticipantState state) => switch (state) {
    battle_proto.ParticipantState.PARTICIPANT_ACTIVE => ParticipantState.active,
    battle_proto.ParticipantState.PARTICIPANT_ELIMINATED => ParticipantState.eliminated,
    battle_proto.ParticipantState.PARTICIPANT_LEFT => ParticipantState.left,
    _ => ParticipantState.unknown,
  };
}
