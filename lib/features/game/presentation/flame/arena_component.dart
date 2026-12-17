import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/battle_grid.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Карта арены: проход, кирпич посегментно (0,5 × 0,5 клетки), металл схемы и
/// металл границы. Граница — клетки, центр которых дальше текущего радиуса
/// арены от центра карты (сервер присылает только радиус); край круга подсвечен.
class ArenaComponent extends Component {
  final BattleView view;

  ArenaComponent({required this.view}) : super(priority: 0);

  static const double _c = WorldScale.cell;

  final _floor = Paint()..color = GamePalette.floor;
  final _floorGrid = Paint()
    ..color = GamePalette.floorGrid
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  final _brick = Paint()..color = GamePalette.brick;
  final _brickLight = Paint()..color = GamePalette.brickLight;
  final _mortar = Paint()
    ..color = GamePalette.mortar
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  final _metal = Paint()..color = GamePalette.metal;
  final _metalLight = Paint()..color = GamePalette.metalLight;
  final _metalDark = Paint()..color = GamePalette.metalDark;
  final _border = Paint()..color = GamePalette.border;
  final _borderLight = Paint()..color = GamePalette.borderLight;
  final _borderEdge = Paint()
    ..color = GamePalette.borderEdge.withValues(alpha: 0.6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  @override
  void render(Canvas canvas) {
    final state = view.value;
    final grid = state?.grid;
    if (state == null || grid == null) return;

    final radius = state.wallRadius;
    canvas.drawRect(Rect.fromLTWH(0, 0, grid.width * _c, grid.height * _c), _floor);

    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final cell = Rect.fromLTWH(x * _c, y * _c, _c, _c);

        if (grid.isBorder(x, y, radius)) {
          _metalBlock(canvas, cell, _border, _borderLight, _metalDark);
          continue;
        }

        switch (grid.kind(x, y)) {
          case CellKind.metal:
            _metalBlock(canvas, cell, _metal, _metalLight, _metalDark);
          case CellKind.brick:
            canvas.drawRect(cell, _floorGrid);
            _bricks(canvas, cell, grid.bricks(x, y));
          case CellKind.empty:
            canvas.drawRect(cell, _floorGrid);
        }
      }
    }

    canvas.drawCircle(Offset(grid.width * _c / 2, grid.height * _c / 2), radius * _c, _borderEdge);
  }

  /// Металлический блок: заливка, светлый скос сверху-слева, тёмный снизу-справа, заклёпка.
  void _metalBlock(Canvas canvas, Rect r, Paint body, Paint light, Paint dark) {
    final bevel = r.width * 0.14;
    canvas.drawRect(r, dark);
    canvas.drawRect(Rect.fromLTWH(r.left, r.top, r.width - bevel, r.height - bevel), light);
    canvas.drawRect(r.deflate(bevel), body);
    canvas.drawRect(Rect.fromCenter(center: r.center, width: bevel * 1.6, height: bevel * 1.6), light);
  }

  /// Целые сегменты кирпича: четверти клетки, каждая — два ряда кладки со сдвигом.
  void _bricks(Canvas canvas, Rect cell, int mask) {
    final h = cell.width / 2;
    const bits = [
      (BrickSegment.topLeft, 0.0, 0.0),
      (BrickSegment.topRight, 1.0, 0.0),
      (BrickSegment.bottomLeft, 0.0, 1.0),
      (BrickSegment.bottomRight, 1.0, 1.0),
    ];

    for (final (bit, sx, sy) in bits) {
      if (mask & bit == 0) continue;
      final seg = Rect.fromLTWH(cell.left + sx * h, cell.top + sy * h, h, h);
      canvas.drawRect(seg, _brick);
      canvas.drawRect(Rect.fromLTWH(seg.left, seg.top, seg.width, seg.height * 0.18), _brickLight);
      // Раствор: середина по высоте и вертикальные швы со сдвигом рядов.
      canvas.drawLine(Offset(seg.left, seg.center.dy), Offset(seg.right, seg.center.dy), _mortar);
      final shift = sx == 0 ? 0.35 : 0.65;
      canvas.drawLine(
        Offset(seg.left + seg.width * shift, seg.top),
        Offset(seg.left + seg.width * shift, seg.center.dy),
        _mortar,
      );
      canvas.drawLine(
        Offset(seg.left + seg.width * (1 - shift), seg.center.dy),
        Offset(seg.left + seg.width * (1 - shift), seg.bottom),
        _mortar,
      );
      canvas.drawRect(seg, _mortar);
    }
  }
}
