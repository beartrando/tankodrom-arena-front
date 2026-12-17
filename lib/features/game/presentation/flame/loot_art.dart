import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart' show HSLColor, IconData, TextPainter, TextSpan, TextStyle, TextDirection;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';

/// Лутбоксы на арене: содержимое видно издалека.
///  - Бонус — парящий кристалл цвета категории (танку / арене) с его знаком внутри.
///  - Редкость — цвет ореола; у редкого и эпического вокруг кружат искры (3 и 6).
/// Каждый лутбокс покачивается со своей фазой, чтобы россыпь не двигалась строем.
class LootArt {
  final Map<int, TextPainter> _icons = {};

  void paint(Canvas canvas, Offset at, double r, BattlePickup pickup, double time, {double angle = 0}) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    _paintUpright(canvas, r, pickup, time);
    canvas.restore();
  }

  void _paintUpright(Canvas canvas, double r, BattlePickup pickup, double time) {
    const center = Offset.zero;
    final phase = (pickup.id.hashCode % 628) / 100;
    final bob = math.sin(time * 2.2 + phase) * r * 0.15;
    final p = center.translate(0, bob);
    final rarity = BonusVisuals.rarity(pickup.rarity);

    _aura(canvas, center, r, rarity, time, phase);

    _crystal(canvas, p, r, pickup.bonus, time + phase);

    _sparkles(canvas, p, r, pickup.rarity, rarity, time + phase);
  }

  /// Мягкий ореол редкости и тень на земле.
  void _aura(Canvas canvas, Offset c, double r, Color rarity, double time, double phase) {
    final pulse = 0.5 + 0.5 * math.sin(time * 3 + phase);
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, r * 0.95), width: r * 1.6, height: r * 0.45),
      Paint()..color = const Color(0x55000000),
    );
    canvas.drawCircle(c, r * (1.55 + 0.1 * pulse), Paint()..color = rarity.withValues(alpha: 0.10 + 0.06 * pulse));
    canvas.drawCircle(c, r * 1.15, Paint()..color = rarity.withValues(alpha: 0.12));
  }

  /// Кристалл бонуса: вытянутый шестигранник с гранями и бликом, знак бонуса внутри.
  /// Цвет кристалла — категория бонуса, знак — белый.
  void _crystal(Canvas canvas, Offset c, double r, BonusKind bonus, double time) {
    final color = BonusVisuals.categoryColor(BonusVisuals.category(bonus));
    final sway = math.sin(time * 1.3) * 0.08;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(sway);

    final top = Offset(0, -r * 1.3);
    final bottom = Offset(0, r * 1.1);
    final ul = Offset(-r * 0.85, -r * 0.35);
    final ur = Offset(r * 0.85, -r * 0.35);
    final ll = Offset(-r * 0.7, r * 0.45);
    final lr = Offset(r * 0.7, r * 0.45);
    final gem = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(ur.dx, ur.dy)
      ..lineTo(lr.dx, lr.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(ll.dx, ll.dy)
      ..lineTo(ul.dx, ul.dy)
      ..close();

    canvas.drawPath(gem, Paint()..color = _shade(color, -0.25));
    // Светлая левая грань и блик сверху.
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(0, 0)
        ..lineTo(ll.dx, ll.dy)
        ..lineTo(ul.dx, ul.dy)
        ..close(),
      Paint()..color = color,
    );
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(ul.dx * 0.55, ul.dy * 0.9)
        ..lineTo(0, -r * 0.45)
        ..close(),
      Paint()..color = const Color(0x99FFFFFF),
    );
    final edge = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(top, Offset.zero, edge);
    canvas.drawLine(Offset.zero, bottom, edge);
    canvas.drawPath(gem, edge..color = const Color(0xAA000000)..strokeWidth = 1.5);

    _bonusSign(canvas, Offset(0, -r * 0.05), r * 0.95, bonus);
    canvas.restore();
  }

  /// Искры редкости: у редкого 3, у эпического 6 кружат вокруг кристалла.
  void _sparkles(Canvas canvas, Offset c, double r, Rarity rarity, Color color, double time) {
    final count = switch (rarity) {
      Rarity.rare => 3,
      Rarity.epic => 6,
      _ => 0,
    };
    final paint = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      final a = time * 1.6 + i * 2 * math.pi / count;
      final p = c + Offset(math.cos(a), math.sin(a) * 0.6) * r * 1.7;
      final s = r * (0.16 + 0.06 * math.sin(time * 5 + i));
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - s)
          ..lineTo(p.dx + s * 0.3, p.dy)
          ..lineTo(p.dx, p.dy + s)
          ..lineTo(p.dx - s * 0.3, p.dy)
          ..close()
          ..moveTo(p.dx - s, p.dy)
          ..lineTo(p.dx, p.dy + s * 0.3)
          ..lineTo(p.dx + s, p.dy)
          ..lineTo(p.dx, p.dy - s * 0.3)
          ..close(),
        paint,
      );
    }
  }

  /// Знак бонуса белым: значок Material.
  void _bonusSign(Canvas canvas, Offset c, double size, BonusKind bonus) {
    final icon = BonusVisuals.icon(bonus);
    final painter = _icon(icon, size);
    painter.paint(canvas, c - Offset(painter.width / 2, painter.height / 2));
  }

  TextPainter _icon(IconData icon, double size) {
    final key = Object.hash(icon.codePoint, size.round());
    return _icons.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: size,
            color: const Color(0xFFFFFFFF),
            shadows: const [Shadow(color: Color(0x99000000), blurRadius: 2)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }

  static Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
