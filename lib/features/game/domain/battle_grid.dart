import 'dart:math' as math;
import 'dart:typed_data';

/// Исходный вид клетки карты.
enum CellKind { empty, brick, metal }

/// Сегменты кирпича: четверти клетки 0,5 × 0,5.
abstract final class BrickSegment {
  static const int topLeft = 1;
  static const int topRight = 2;
  static const int bottomLeft = 4;
  static const int bottomRight = 8;
  static const int full = 15;
}

/// Клетка из снимка: индекс y * width + x.
class GridCellUpdate {
  final int index;
  final CellKind kind;
  final int bricks;

  const GridCellUpdate(this.index, this.kind, this.bricks);
}

/// Клетки из одного снимка: ключевой кадр (все непустые) или изменения.
class GridUpdate {
  final int width;
  final int height;
  final int revision;
  final bool keyframe;
  final int baseRevision;
  final List<GridCellUpdate> cells;

  const GridUpdate({
    required this.width,
    required this.height,
    required this.revision,
    required this.keyframe,
    this.baseRevision = 0,
    this.cells = const [],
  });
}

/// Карта арены, собранная из снимков: ключевой кадр заменяет всё, изменения
/// ложатся на прошлую карту. Клиент её не меняет — только показывает.
class BattleGrid {
  final int width;
  final int height;

  /// Ревизия, до которой карта собрана.
  final int revision;

  final Uint8List _kinds;
  final Uint8List _bricks;

  BattleGrid._(this.width, this.height, this.revision, this._kinds, this._bricks);

  factory BattleGrid.empty(int width, int height) =>
      BattleGrid._(width, height, 0, Uint8List(width * height), Uint8List(width * height));

  /// Карта после [update] поверх [previous]. Изменения без подходящей прошлой карты
  /// (другой размер) ложатся на пустую — ближайший ключевой кадр всё выправит.
  /// Устаревшее изменение (ревизия не новее карты) не применяется.
  static BattleGrid? merge(BattleGrid? previous, GridUpdate? update) {
    if (update == null || update.width <= 0 || update.height <= 0) return previous;

    final sameSize = previous != null && previous.width == update.width && previous.height == update.height;

    if (!update.keyframe && sameSize && update.revision <= previous.revision) return previous;

    final size = update.width * update.height;
    final fresh = update.keyframe || !sameSize;
    final kinds = fresh ? Uint8List(size) : Uint8List.fromList(previous._kinds);
    final bricks = fresh ? Uint8List(size) : Uint8List.fromList(previous._bricks);

    for (final cell in update.cells) {
      if (cell.index < 0 || cell.index >= size) continue;
      kinds[cell.index] = cell.kind.index;
      bricks[cell.index] = cell.kind == CellKind.brick ? cell.bricks & BrickSegment.full : 0;
    }

    return BattleGrid._(update.width, update.height, update.revision, kinds, bricks);
  }

  bool contains(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  /// Исходный вид клетки; за картой — металл.
  CellKind kind(int x, int y) => contains(x, y) ? CellKind.values[_kinds[y * width + x]] : CellKind.metal;

  /// Маска целых сегментов кирпича (0 — разрушен или не кирпич).
  int bricks(int x, int y) => contains(x, y) ? _bricks[y * width + x] : 0;

  /// Клетка — граница арены: центр дальше [radius] от центра карты или за картой.
  bool isBorder(int x, int y, double radius) {
    if (!contains(x, y)) return true;
    final dx = x + 0.5 - width / 2;
    final dy = y + 0.5 - height / 2;
    return math.sqrt(dx * dx + dy * dy) > radius;
  }
}
