import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Верхняя панель: назад, число игроков на арене, рейтинг, снаряды в очереди
/// (идёт перезарядка — значок тусклый), жизни.
class GameHud extends StatelessWidget {
  final int players;
  final int lives;

  /// Снарядов осталось и в полной очереди; [reloading] — идёт перезарядка.
  final int shells;
  final int burst;
  final bool reloading;
  final VoidCallback onBack;

  /// Показать/скрыть таблицу рейтинга.
  final VoidCallback onRating;

  const GameHud({
    super.key,
    required this.players,
    required this.lives,
    this.shells = 0,
    this.burst = 0,
    this.reloading = false,
    required this.onBack,
    required this.onRating,
  });

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      shadows: [Shadow(blurRadius: 4, color: Colors.black)],
    );
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: onBack,
              ),
              const SizedBox(width: 8),
              Text(S.of(context).gamePlayers(players), style: style),
              const Spacer(),
              IconButton(
                key: const ValueKey('ratingButton'),
                icon: const Icon(Icons.leaderboard, color: Colors.white),
                tooltip: S.of(context).gameRating,
                onPressed: onRating,
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.keyboard_double_arrow_up,
                key: const ValueKey('shellsIcon'),
                color: GamePalette.playerShot.withValues(alpha: reloading ? 0.4 : 1),
              ),
              const SizedBox(width: 4),
              Text('$shells/$burst', key: const ValueKey('shells'), style: style),
              const SizedBox(width: 12),
              const Icon(Icons.favorite, color: Color(0xFFEC407A)),
              const SizedBox(width: 6),
              Text('$lives', style: style),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
