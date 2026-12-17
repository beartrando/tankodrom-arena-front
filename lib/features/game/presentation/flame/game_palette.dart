import 'dart:ui';

abstract final class GamePalette {
  static const background = Color(0xFF05080D);
  static const floor = Color(0xFF151A1F);
  static const floorGrid = Color(0xFF1D242B);

  /// Кирпич: тело, светлый край и раствор.
  static const brick = Color(0xFFB5542E);
  static const brickLight = Color(0xFFD9784A);
  static const mortar = Color(0xFF5A2A17);

  /// Металл схемы.
  static const metal = Color(0xFF9EA7AD);
  static const metalLight = Color(0xFFDCE3E8);
  static const metalDark = Color(0xFF5C666D);

  /// Металл границы арены — холоднее металла схемы.
  static const border = Color(0xFF3F6B86);
  static const borderLight = Color(0xFF7FB2D1);
  static const borderEdge = Color(0xFF4FC3F7);

  static const player = Color(0xFF4CAF50);
  static const playerLight = Color(0xFFC8E6C9);
  static const enemy = Color(0xFFE53935);
  static const enemyLight = Color(0xFFFFCDD2);
  static const tread = Color(0xFF1B1F22);
  static const playerShot = Color(0xFFFFEB3B);
  static const enemyShot = Color(0xFFFF7043);
}

/// Масштаб мира: снимок — в клетках, рисуем в единицах, где клетка = [cell].
abstract final class WorldScale {
  static const double cell = 32;
}
