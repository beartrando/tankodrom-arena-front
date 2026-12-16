import 'package:flutter_test/flutter_test.dart';
import 'package:front/app_game.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';

class _CapturingClient implements AuthorizedHttpClient {
  final List<Object?> bodies = [];

  @override
  Future<HttpResponse> post(String path, {Object? body}) async {
    bodies.add(body);
    return const HttpResponse(statusCode: 200, body: '{}');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('BattleClient.init: кнопка «без ботов»', () {
    test('первый запрос без битвы — noBots в теле', () async {
      final http = _CapturingClient();

      await BattleClient(http).init(null, true);

      expect(http.bodies.single, {'game': 'GAME_TANKODROM_ARENA', 'noBots': true});
    });

    test('опрос с battleId — noBots не уходит', () async {
      final http = _CapturingClient();

      await BattleClient(http).init('b1', true);

      expect(http.bodies.single, {'game': 'GAME_TANKODROM_ARENA', 'battleId': 'b1'});
    });

    test('тренировка: training только в первом запросе', () async {
      final http = _CapturingClient();

      await BattleClient(http).init(null, false, true);
      await BattleClient(http).init('b1', false, true);

      expect(http.bodies, [
        {'game': 'GAME_TANKODROM_ARENA', 'training': true},
        {'game': 'GAME_TANKODROM_ARENA', 'battleId': 'b1'},
      ]);
    });

    test('обычный Play — без noBots', () async {
      final http = _CapturingClient();

      await BattleClient(http).init();

      expect(http.bodies.single, {'game': 'GAME_TANKODROM_ARENA'});
    });
  });

  test('Spin Sword Arena: игра сборки уходит в каждом запросе входа', () async {
    final http = _CapturingClient();

    await BattleClient(http, game: AppGame.spinSword).init(null, false, true);

    expect(http.bodies.single, {'game': 'GAME_SPIN_SWORD', 'training': true});
  });

  test('игра сборки: по умолчанию Tankodrom Arena; spinswordarena — Spin Sword Arena', () {
    expect(appGame, AppGame.tankodromArena);
    expect(AppGame.parse('spinswordarena'), AppGame.spinSword);
    expect(AppGame.parse(''), AppGame.tankodromArena);
    expect(AppGame.spinSword.title, 'Spin Sword Arena');
  });
}
