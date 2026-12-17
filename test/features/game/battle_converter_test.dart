import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_grid.dart';
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/direction.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';

battle_proto.Vec2 _v(double x, double y) => battle_proto.Vec2()
  ..x = x
  ..y = y;

void main() {
  group('BattleConverter', () {
    test('properties carry the map; queued and formed battles', () {
      final properties = BattleConverter.propertiesFromProto(
        battle_proto.BattleProperties()
          ..id = 'b1'
          ..status = battle_proto.BattleStatus.MATCHED
          ..playerIds.addAll(['me', 'enemy'])
          ..map = (battle_proto.BattleMap()
            ..width = 26
            ..height = 26),
      );

      expect(properties.hasMap, isTrue);
      expect(properties.isFormed, isTrue);
      expect(properties.isQueued, isFalse);
      expect(properties.playerIds, ['me', 'enemy']);

      final queued = BattleConverter.propertiesFromProto(
        battle_proto.BattleProperties()
          ..id = 'b2'
          ..status = battle_proto.BattleStatus.CREATED,
      );

      expect(queued.isQueued, isTrue);
      expect(queued.hasMap, isFalse);
    });

    test('parses the gateway JSON of BattlePropertiesResponse', () {
      final properties = BattleClient.parseProperties(
        '{"properties":{"id":"b1","status":4,"playerIds":["me"],"botIds":[],'
        '"map":{"width":26,"height":26},"createdAt":"2026-12-03T10:00:00.000Z"}}',
      )!;

      expect(properties.id, 'b1');
      expect(properties.status, BattleStatus.started);
      expect(properties.mapWidth, 26);
      expect(BattleClient.parseProperties('{}'), isNull);
    });

    test('снимок → модель: танк, снаряд, лутбокс', () {
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..connected = true
            ..position = _v(10, 20)
            ..lives = 4
            ..size = 2
            ..hull = battle_proto.Direction.DIRECTION_RIGHT
            ..turret = battle_proto.Direction.DIRECTION_UP
            ..moving = true
            ..speed = 5
            ..shells = 1
            ..burst = 3
            ..reloadUntil = (Timestamp()..seconds = Int64(2000000000))
            ..invulnerableUntil = (Timestamp()..seconds = Int64(2000000000)),
        )
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'enemy'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ELIMINATED,
        )
        ..projectiles.add(
          battle_proto.BattleProjectile()
            ..id = 'p1'
            ..ownerId = 'me'
            ..position = _v(11, 20)
            ..velocity = _v(0, -12)
            ..radius = 0.2
            ..direction = battle_proto.Direction.DIRECTION_UP,
        )
        ..pickups.add(
          battle_proto.BattlePickup()
            ..id = 'l1'
            ..position = _v(5, 5)
            ..radius = 0.75
            ..rarity = battle_proto.Rarity.RARITY_RARE
            ..bonus = battle_proto.BonusKind.BONUS_SHELL,
        );

      final state = BattleConverter.fromProto(proto);
      final me = state.participant('me')!;

      expect(state.isStarted, isTrue);
      expect(me.position, const Vec2(10, 20));
      expect(me.hull, Direction.right);
      expect(me.turret, Direction.up);
      expect(me.velocity, const Vec2(5, 0));
      expect(me.shells, 1);
      expect(me.burst, 3);
      expect(me.isReloading(DateTime.utc(2026)), isFalse, reason: 'снаряд в очереди есть — стреляет');
      expect(me.isInvulnerable(DateTime.utc(2026)), isTrue);
      expect(
        BattleConverter.fromProto(proto..participants.first.shells = 0).participant('me')!.isReloading(DateTime.utc(2026)),
        isTrue,
        reason: 'очередь пуста до reload_until',
      );
      expect(state.participant('enemy')!.isActive, isFalse);
      expect(state.participant('enemy')!.velocity, Vec2.zero);
      expect(state.participant('enemy')!.size, 2);

      final shell = state.projectiles.single;
      expect(shell.velocity, const Vec2(0, -12));
      expect(shell.direction, Direction.up);

      final pickup = state.pickups.single;
      expect(pickup.bonus, BonusKind.shell);
      expect(pickup.rarity, Rarity.rare);
    });

    test('намерение → proto: направления движения и огня', () {
      final proto = BattleConverter.intentToProto(const BattleIntent(move: Direction.left, fire: Direction.down));

      expect(proto.moveDirection, battle_proto.Direction.DIRECTION_LEFT);
      expect(proto.fireDirection, battle_proto.Direction.DIRECTION_DOWN);
      expect(BattleConverter.intentToProto(const BattleIntent()).moveDirection, battle_proto.Direction.DIRECTION_NONE);
    });

    group('сетка', () {
      battle_proto.BattleObject withGrid(battle_proto.BattleGrid grid) => battle_proto.BattleObject()
        ..id = 'b1'
        ..grid = grid;

      battle_proto.BattleCell cell(int index, battle_proto.CellKind kind, [int bricks = 0]) => battle_proto.BattleCell()
        ..index = index
        ..kind = kind
        ..bricks = bricks;

      test('ключевой кадр, затем изменения поверх прошлой карты', () {
        final key = BattleConverter.fromProto(withGrid(battle_proto.BattleGrid()
          ..width = 4
          ..height = 4
          ..revision = 3
          ..keyframe = true
          ..cells.addAll([
            cell(0, battle_proto.CellKind.CELL_METAL),
            cell(5, battle_proto.CellKind.CELL_BRICK, 15),
          ])));

        expect(key.mapWidth, 4);
        expect(key.grid!.kind(0, 0), CellKind.metal);
        expect(key.grid!.kind(1, 1), CellKind.brick);
        expect(key.grid!.bricks(1, 1), 15);

        final delta = BattleConverter.fromProto(
          withGrid(battle_proto.BattleGrid()
            ..width = 4
            ..height = 4
            ..revision = 4
            ..baseRevision = 3
            ..cells.add(cell(5, battle_proto.CellKind.CELL_BRICK, BrickSegment.bottomLeft))),
          previousGrid: key.grid,
        );

        expect(delta.grid!.kind(0, 0), CellKind.metal, reason: 'не изменилась — с прошлой карты');
        expect(delta.grid!.bricks(1, 1), BrickSegment.bottomLeft);

        // Устаревшее изменение не откатывает карту.
        final stale = BattleConverter.fromProto(
          withGrid(battle_proto.BattleGrid()
            ..width = 4
            ..height = 4
            ..revision = 2
            ..cells.add(cell(5, battle_proto.CellKind.CELL_BRICK, 15))),
          previousGrid: delta.grid,
        );
        expect(stale.grid!.bricks(1, 1), BrickSegment.bottomLeft);

        // Новый ключевой кадр заменяет всё.
        final next = BattleConverter.fromProto(
          withGrid(battle_proto.BattleGrid()
            ..width = 4
            ..height = 4
            ..revision = 9
            ..keyframe = true),
          previousGrid: delta.grid,
        );
        expect(next.grid!.kind(0, 0), CellKind.empty);
      });

      test('снимок без сетки — карта прошлого снимка', () {
        final key = BattleConverter.fromProto(withGrid(battle_proto.BattleGrid()
          ..width = 2
          ..height = 2
          ..keyframe = true
          ..cells.add(cell(3, battle_proto.CellKind.CELL_METAL))));

        final next = BattleConverter.fromProto(battle_proto.BattleObject()..id = 'b1', previousGrid: key.grid);
        expect(next.grid!.kind(1, 1), CellKind.metal);
      });

      test('граница: клетки за радиусом арены', () {
        final grid = BattleConverter.fromProto(withGrid(battle_proto.BattleGrid()
          ..width = 26
          ..height = 26
          ..keyframe = true)).grid!;

        expect(grid.isBorder(0, 0, 13), isTrue, reason: 'угол карты за кругом');
        expect(grid.isBorder(12, 12, 13), isFalse);
        expect(grid.isBorder(12, 0, 13), isFalse, reason: 'центр клетки (12.5, 0.5) на расстоянии 12.5');
        expect(grid.isBorder(12, 0, 12), isTrue);
        expect(grid.isBorder(-1, 5, 13), isTrue, reason: 'за картой');
      });
    });

    test('снимок: номер подтверждённого пакета участника, номер шага и время мира', () {
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..tick = 42
        ..worldTimeMs = 2105
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..lastIntentSeq = 17,
        );

      final state = BattleConverter.fromProto(proto);

      expect(state.tick, 42);
      expect(state.worldTimeMs, 2105);
      expect(state.participant('me')!.lastIntentSeq, 17);
    });

    test('снимок старого engine без новых полей — нули', () {
      final state = BattleConverter.fromProto(
        battle_proto.BattleObject()
          ..id = 'b1'
          ..participants.add(battle_proto.BattleParticipant()..profileId = 'me'),
      );

      expect(state.tick, 0);
      expect(state.worldTimeMs, 0);
      expect(state.participant('me')!.lastIntentSeq, 0);
      expect(state.arenaRadius, 0);
    });

    test('сужение арены: граница на текущем радиусе из снимка', () {
      final properties = BattleProperties(
        id: 'b1',
        status: BattleStatus.started,
        playerIds: const ['me'],
        mapWidth: 26,
        mapHeight: 20,
      );
      BattleState snapshot(double radius) => BattleConverter.fromProto(
        battle_proto.BattleObject()
          ..id = 'b1'
          ..arenaRadius = radius,
        properties: properties,
      );

      expect(snapshot(7).arenaRadius, 7);
      expect(snapshot(7).fullArenaRadius, 10);
      expect(snapshot(7).wallRadius, 7);
      // Нет радиуса (0) или радиус больше карты — полный круг.
      expect(snapshot(0).wallRadius, 10);
      expect(snapshot(50).wallRadius, 10);
    });
  });
}
