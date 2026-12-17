import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';

/// Категория бонуса: танку (жизнь, снаряд) или арене (шире, уже).
enum LootCategory { tank, arena }

/// Цвета и значки бонусов и редкостей. Свои ассеты: Material-значки, без внешних картинок.
abstract final class BonusVisuals {
  static LootCategory category(BonusKind kind) => switch (kind) {
    BonusKind.arenaGrow || BonusKind.arenaShrink => LootCategory.arena,
    _ => LootCategory.tank,
  };

  /// Цвет категории — цвет кристалла на арене. Отличается от цветов редкости
  /// (серый, синий, фиолетовый — ореол и искры).
  static Color categoryColor(LootCategory category) => switch (category) {
    LootCategory.tank => const Color(0xFF66BB6A),
    LootCategory.arena => const Color(0xFFEC407A),
  };

  static Color rarity(Rarity rarity) => switch (rarity) {
    Rarity.rare => const Color(0xFF42A5F5),
    Rarity.epic => const Color(0xFFAB47BC),
    _ => const Color(0xFFB0BEC5),
  };

  static Color bonus(BonusKind kind) => switch (kind) {
    BonusKind.heart => const Color(0xFFEC407A),
    BonusKind.shell => const Color(0xFFFFA726),
    BonusKind.arenaGrow => const Color(0xFF66BB6A),
    BonusKind.arenaShrink => const Color(0xFFE53935),
    BonusKind.unknown => Colors.white,
  };

  static IconData icon(BonusKind kind) => switch (kind) {
    BonusKind.heart => Icons.favorite,
    BonusKind.shell => Icons.keyboard_double_arrow_up,
    BonusKind.arenaGrow => Icons.open_in_full,
    BonusKind.arenaShrink => Icons.close_fullscreen,
    BonusKind.unknown => Icons.help_outline,
  };
}

/// Значок бонуса заданного размера.
class BonusIcon extends StatelessWidget {
  final BonusKind kind;
  final double size;

  const BonusIcon(this.kind, {super.key, this.size = 20});

  @override
  Widget build(BuildContext context) => Icon(BonusVisuals.icon(kind), size: size, color: BonusVisuals.bonus(kind));
}
