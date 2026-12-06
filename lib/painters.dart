import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'game.dart';
import 'models.dart';

Color shade(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  return hsl
      .withLightness((hsl.lightness + amount).clamp(0.0, 1.0).toDouble())
      .toColor();
}

/// رسمة السواق (صدر + راس)
void drawDriverBust(Canvas c, Offset o, double r, Driver d,
    {bool face = false}) {
  final p = Paint();
  // الكتاف
  p.color = d.shirt;
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(o.dx, o.dy + r * 1.9), width: r * 3.4, height: r * 2.2),
      Radius.circular(r * 0.8),
    ),
    p,
  );
  if (d.scarf) {
    p.color = d.hat;
    c.drawCircle(o, r * 1.2, p);
    c.drawRect(
        Rect.fromLTWH(o.dx - r * 1.1, o.dy, r * 2.2, r * 1.3), p);
    if (face) {
      p.color = d.skin;
      c.drawCircle(Offset(o.dx, o.dy + r * 0.05), r * 0.82, p);
    }
  } else {
    p.color = d.skin;
    c.drawCircle(o, r, p);
    // الودان
    c.drawCircle(Offset(o.dx - r, o.dy + r * 0.1), r * 0.2, p);
    c.drawCircle(Offset(o.dx + r, o.dy + r * 0.1), r * 0.2, p);
    // الطاقية
    p.color = d.hat;
    c.drawArc(Rect.fromCircle(center: o, radius: r * 1.05), math.pi, math.pi,
        true, p);
  }
  if (face) {
    p.color = const Color(0xFF3E2723);
    c.drawCircle(Offset(o.dx - r * 0.3, o.dy + r * 0.1), r * 0.09, p);
    c.drawCircle(Offset(o.dx + r * 0.3, o.dy + r * 0.1), r * 0.09, p);
    p
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07;
    c.drawArc(
      Rect.fromCenter(
          center: Offset(o.dx, o.dy + r * 0.35),
          width: r * 0.6,
          height: r * 0.35),
      0,
      math.pi,
      false,
      p,
    );
  }
}

/// التوكتوك من ورا. cx = المنتصف، by = أرضية التوكتوك، W = العرض
void drawTukRear(Canvas c, double cx, double by, double W, Color body, Driver d,
    {double tilt = 0, double bounce = 0}) {
  c.save();
  c.translate(cx, by - bounce);
  c.rotate(tilt);
  final p = Paint();
  final dark = shade(body, -0.18);

  // ضل
  p.color = const Color(0x55000000);
  c.drawOval(
      Rect.fromCenter(
          center: Offset(0, W * 0.02), width: W * 1.05, height: W * 0.16),
      p);

  // العجلات
  p.color = const Color(0xFF212121);
  for (final s in const [-1.0, 1.0]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.36 * W - 0.09 * W, -0.24 * W, 0.18 * W, 0.26 * W),
        Radius.circular(W * 0.05),
      ),
      p,
    );
  }

  // الجسم السفلي
  p.color = body;
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(-0.40 * W, -0.50 * W, 0.40 * W, -0.10 * W),
      Radius.circular(W * 0.08),
    ),
    p,
  );
  // الصدام
  p.color = dark;
  c.drawRect(Rect.fromLTRB(-0.36 * W, -0.16 * W, 0.36 * W, -0.09 * W), p);
  // اللوحة
  p.color = const Color(0xFFFFF59D);
  c.drawRect(Rect.fromLTRB(-0.09 * W, -0.31 * W, 0.09 * W, -0.21 * W), p);
  // الأنوار
  p.color = const Color(0xFFE53935);
  c.drawRect(Rect.fromLTRB(-0.37 * W, -0.45 * W, -0.26 * W, -0.34 * W), p);
  c.drawRect(Rect.fromLTRB(0.26 * W, -0.45 * W, 0.37 * W, -0.34 * W), p);

  // الكابينة
  p.color = body;
  c.drawRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTRB(-0.36 * W, -1.00 * W, 0.36 * W, -0.48 * W),
      topLeft: Radius.circular(W * 0.14),
      topRight: Radius.circular(W * 0.14),
    ),
    p,
  );
  // السقف
  p.color = dark;
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(-0.42 * W, -1.07 * W, 0.42 * W, -0.95 * W),
      Radius.circular(W * 0.06),
    ),
    p,
  );
  // الازاز + السواق
  final win = RRect.fromRectAndRadius(
    Rect.fromLTRB(-0.27 * W, -0.92 * W, 0.27 * W, -0.56 * W),
    Radius.circular(W * 0.05),
  );
  p.color = const Color(0xFF263238);
  c.drawRRect(win, p);
  c.save();
  c.clipRRect(win);
  drawDriverBust(c, Offset(0, -0.76 * W), 0.085 * W, d);
  c.restore();
  // لمعة على الازاز
  p.color = const Color(0x22FFFFFF);
  c.drawRect(Rect.fromLTRB(-0.24 * W, -0.9 * W, -0.1 * W, -0.58 * W), p);

  c.restore();
}

/// عربية من ورا (الترافيك)
void drawCarRear(
    Canvas c, double cx, double by, double W, Color body, int kind) {
  if (W < 2) return;
  final H = kind == 0 ? 0.78 * W : 1.05 * W;
  c.save();
  c.translate(cx, by);
  final p = Paint();
  p.color = const Color(0x44000000);
  c.drawOval(
      Rect.fromCenter(
          center: const Offset(0, 0), width: W * 1.1, height: W * 0.14),
      p);
  p.color = const Color(0xFF212121);
  for (final s in const [-1.0, 1.0]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.42 * W - 0.07 * W, -0.2 * W, 0.14 * W, 0.2 * W),
        Radius.circular(W * 0.04),
      ),
      p,
    );
  }
  p.color = body;
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(-0.5 * W, -0.55 * H, 0.5 * W, -0.1 * H),
      Radius.circular(W * 0.07),
    ),
    p,
  );
  final cw = kind == 0 ? 0.40 : 0.48;
  c.drawRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTRB(-cw * W, -H, cw * W, -0.5 * H),
      topLeft: Radius.circular(W * 0.12),
      topRight: Radius.circular(W * 0.12),
    ),
    p,
  );
  p.color = const Color(0xFF37474F);
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(-(cw - 0.07) * W, -0.93 * H, (cw - 0.07) * W, -0.58 * H),
      Radius.circular(W * 0.05),
    ),
    p,
  );
  p.color = const Color(0xFFE53935);
  c.drawRect(Rect.fromLTRB(-0.47 * W, -0.5 * H, -0.32 * W, -0.38 * H), p);
  c.drawRect(Rect.fromLTRB(0.32 * W, -0.5 * H, 0.47 * W, -0.38 * H), p);
  p.color = const Color(0xFFFFF59D);
  c.drawRect(Rect.fromLTRB(-0.1 * W, -0.36 * H, 0.1 * W, -0.26 * H), p);
  c.restore();
}

/// معاينة التوكتوك في القائمة
class TukPreviewPainter extends CustomPainter {
  final Driver driver;
  final Color color;
  TukPreviewPainter(this.driver, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final W = math.min(size.width * 0.55, size.height * 0.82);
    final by = size.height * 0.9;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(size.width / 2, by),
          width: W * 1.7,
          height: W * 0.32),
      Paint()..color = const Color(0x33FFFFFF),
    );
    drawTukRear(canvas, size.width / 2, by, W, color, driver);
  }

  @override
  bool shouldRepaint(covariant TukPreviewPainter old) =>
      old.driver != driver || old.color != color;
}

/// صورة السواق الصغيرة
class DriverAvatarPainter extends CustomPainter {
  final Driver driver;
  DriverAvatarPainter(this.driver);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, size.width / 2, Paint()..color = const Color(0x33FFFFFF));
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: size.width / 2)));
    drawDriverBust(canvas, Offset(size.width / 2, size.height * 0.42),
        size.width * 0.19, driver,
        face: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DriverAvatarPainter old) => old.driver != driver;
}

class _Seg {
  double x1 = 0, y1 = 0, w1 = 0, x2 = 0, y2 = 0, w2 = 0;
  bool ok = false;
  int idx = 0;
}

class GamePainter extends CustomPainter {
  final Game g;
  GamePainter(this.g);

  @override
  bool shouldRepaint(covariant GamePainter old) => true;

  double _zOf(Object o) {
    if (o is Prop) return o.z;
    if (o is Car) return o.z;
    return (o as Spot).z;
  }

  void _quad(Canvas c, Paint p, double x1, double y1, double w1, double x2,
      double y2, double w2) {
    final path = Path()
      ..moveTo(x1 - w1, y1)
      ..lineTo(x2 - w2, y2)
      ..lineTo(x2 + w2, y2)
      ..lineTo(x1 + w1, y1)
      ..close();
    c.drawPath(path, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizon = h * 0.40;
    canvas.save();
    if (g.shake > 0) {
      canvas.translate(math.sin(g.clock * 60) * g.shake * 12,
          math.cos(g.clock * 47) * g.shake * 9);
    }

    _sky(canvas, w, horizon);
    canvas.drawRect(Rect.fromLTWH(-30, horizon, w + 60, h - horizon + 30),
        Paint()..color = const Color(0xFFD8B26E));

    // حساب القطع
    final base = (g.pos / segLen).floor();
    final basePercent = (g.pos % segLen) / segLen;
    final segs = <_Seg>[];
    double x = 0;
    double dx = -curveAt(base) * basePercent;
    for (int n = 0; n < drawDist; n++) {
      final idx = base + n;
      final s = _Seg()..idx = idx;
      final z1 = idx * segLen - g.pos;
      final z2 = z1 + segLen;
      if (z1 > camDepth) {
        final s1 = camDepth / z1;
        final s2 = camDepth / z2;
        s.x1 = w / 2 + s1 * (x - g.playerX * roadW) * w / 2;
        s.x2 = w / 2 + s2 * (x + dx - g.playerX * roadW) * w / 2;
        s.y1 = horizon + s1 * camH * h / 2;
        s.y2 = horizon + s2 * camH * h / 2;
        s.w1 = s1 * roadW * w / 2;
        s.w2 = s2 * roadW * w / 2;
        s.ok = true;
      }
      segs.add(s);
      x += dx;
      dx += curveAt(idx);
    }

    // توزيع العناصر على القطع
    final buckets = <int, List<Object>>{};
    void add(double z, Object o) {
      final n = (z / segLen).floor() - base;
      if (n >= 1 && n < drawDist) {
        (buckets[n] ??= <Object>[]).add(o);
      }
    }

    for (final p in g.props) {
      add(p.z, p);
    }
    for (final c in g.cars) {
      add(c.z, c);
    }
    if (g.target != null) add(g.target!.z, g.target!);

    final p = Paint()..isAntiAlias = false;
    for (int n = drawDist - 1; n >= 1; n--) {
      final s = segs[n];
      if (!s.ok) continue;

      // الأرض (ألوان متبادلة)
      if ((s.idx ~/ 4) % 2 == 1) {
        p.color = const Color(0xFFCDA663);
        canvas.drawRect(Rect.fromLTRB(-30, s.y2, w + 30, s.y1 + 1), p);
      }
      // الرصيف
      p.color = (s.idx ~/ 2) % 2 == 0
          ? const Color(0xFFC62828)
          : const Color(0xFFF5F5F5);
      _quad(canvas, p, s.x1, s.y1, s.w1 * 1.1, s.x2, s.y2, s.w2 * 1.1);
      // الأسفلت
      p.color = (s.idx ~/ 4) % 2 == 0
          ? const Color(0xFF4A4A4A)
          : const Color(0xFF454545);
      _quad(canvas, p, s.x1, s.y1, s.w1, s.x2, s.y2, s.w2);
      // خطوط الحارات
      if ((s.idx ~/ 3) % 2 == 0) {
        p.color = const Color(0xCCFFFFFF);
        for (final o in const [-0.33, 0.33]) {
          _quad(canvas, p, s.x1 + o * s.w1, s.y1, s.w1 * 0.02,
              s.x2 + o * s.w2, s.y2, s.w2 * 0.02);
        }
      }

      // العناصر
      final items = buckets[n];
      if (items != null) {
        for (final o in items) {
          final pct = ((_zOf(o) - s.idx * segLen) / segLen)
              .clamp(0.0, 1.0)
              .toDouble();
          final cx = s.x1 + (s.x2 - s.x1) * pct;
          final cy = s.y1 + (s.y2 - s.y1) * pct;
          final cw = s.w1 + (s.w2 - s.w1) * pct;
          if (o is Prop) {
            _drawProp(canvas, o, cx, cy, cw);
          } else if (o is Car) {
            drawCarRear(canvas, cx + o.x * cw, cy,
                (o.kind == 0 ? 0.5 : 0.62) * cw, o.color, o.kind);
          } else if (o is Spot) {
            _drawSpot(canvas, o, cx, cy, cw);
          }
        }
      }
    }

    // التوكتوك بتاعنا
    final blink = g.invuln > 0 && (g.clock * 14).floor() % 2 == 0;
    if (!blink) {
      final tw = w * 0.27;
      final bounce = (math.sin(g.clock * 35) * 2.5 * (g.speed / baseMax))
          .abs();
      drawTukRear(canvas, w / 2, h * 0.86, tw, g.tukColor, g.driver,
          tilt: g.steer * 0.07, bounce: bounce);
    }
    canvas.restore();
  }

  void _sky(Canvas canvas, double w, double horizon) {
    final sky = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, horizon),
        const [Color(0xFF3FA9F5), Color(0xFFFFE0B2)],
      );
    canvas.drawRect(Rect.fromLTWH(-30, -30, w + 60, horizon + 30), sky);
    canvas.drawCircle(Offset(w * 0.72, horizon * 0.62), 30,
        Paint()..color = const Color(0xCCFFF59D));
    final rnd = math.Random(5);
    final sp = Paint()..color = const Color(0xFFB59A7A);
    double x = -10;
    while (x < w + 10) {
      final bw = 18 + rnd.nextDouble() * 36;
      final bh = 10 + rnd.nextDouble() * 55;
      canvas.drawRect(Rect.fromLTWH(x, horizon - bh, bw, bh + 2), sp);
      // مئذنة من حين لآخر
      if (rnd.nextInt(7) == 0) {
        canvas.drawRect(Rect.fromLTWH(x + bw / 2 - 2, horizon - bh - 26, 4, 28), sp);
        canvas.drawCircle(Offset(x + bw / 2, horizon - bh - 28), 4, sp);
      }
      x += bw + rnd.nextDouble() * 5;
    }
  }

  void _drawProp(Canvas canvas, Prop p, double cx, double by, double cw) {
    final sx = cx + p.x * cw;
    final pw = p.w * cw;
    final ph = p.h * cw;
    if (pw < 1.5) return;
    final paint = Paint();
    switch (p.kind) {
      case PropKind.building:
        paint.color = p.color;
        canvas.drawRect(Rect.fromLTWH(sx - pw / 2, by - ph, pw, ph), paint);
        paint.color = shade(p.color, -0.14);
        canvas.drawRect(
            Rect.fromLTWH(sx - pw / 2, by - ph, pw, ph * 0.06), paint);
        if (pw > 12) {
          const cols = 3;
          final rows = math.min(7, math.max(2, (p.h * 1.3).floor()));
          final cellW = pw / cols;
          final cellH = (ph * 0.8) / rows;
          for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
              paint.color = (r * 3 + c + p.seed) % 5 == 0
                  ? const Color(0xFFFFEB3B)
                  : const Color(0xFF455A64);
              canvas.drawRect(
                Rect.fromLTWH(
                  sx - pw / 2 + c * cellW + cellW * 0.22,
                  by - ph * 0.9 + r * cellH + cellH * 0.2,
                  cellW * 0.55,
                  cellH * 0.55,
                ),
                paint,
              );
            }
          }
          paint.color = p.color2;
          canvas.drawRect(
              Rect.fromLTWH(sx - cellW * 0.3, by - cellH * 0.9, cellW * 0.6,
                  cellH * 0.9),
              paint);
        }
        break;
      case PropKind.palm:
        paint.color = const Color(0xFF8D6E63);
        final trunkW = math.max(2.0, pw * 0.18);
        canvas.drawRect(
            Rect.fromLTWH(sx - trunkW / 2, by - ph * 0.85, trunkW, ph * 0.85),
            paint);
        paint
          ..color = const Color(0xFF2E7D32)
          ..strokeWidth = math.max(1.5, pw * 0.09)
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        final top = Offset(sx, by - ph * 0.85);
        for (final a in const [-2.7, -2.2, -1.57, -0.94, -0.44]) {
          final tip = Offset(top.dx + math.cos(a) * pw * 0.55,
              top.dy + math.sin(a) * pw * 0.35 + pw * 0.25);
          canvas.drawLine(top, tip, paint);
        }
        break;
      case PropKind.tree:
        paint.color = const Color(0xFF6D4C41);
        canvas.drawRect(
            Rect.fromLTWH(sx - pw * 0.08, by - ph * 0.5, pw * 0.16, ph * 0.5),
            paint);
        paint.color = const Color(0xFF388E3C);
        canvas.drawCircle(Offset(sx, by - ph * 0.65), pw * 0.5, paint);
        break;
      case PropKind.stall:
        paint.color = p.color;
        canvas.drawRect(Rect.fromLTWH(sx - pw / 2, by - ph, pw, ph), paint);
        const stripes = 5;
        final sw = pw / stripes;
        for (int i = 0; i < stripes; i++) {
          paint.color = i.isEven ? p.color2 : Colors.white;
          canvas.drawRect(
              Rect.fromLTWH(sx - pw / 2 + i * sw, by - ph, sw, ph * 0.28),
              paint);
        }
        paint.color = const Color(0xFF5D4037);
        canvas.drawRect(
            Rect.fromLTWH(sx - pw / 2, by - ph * 0.3, pw, ph * 0.3), paint);
        break;
    }
  }

  void _drawSpot(Canvas canvas, Spot t, double cx, double by, double cw) {
    final pulse = 0.5 + 0.5 * math.sin(g.clock * 5);
    final rx = math.max(4.0, 0.42 * cw);
    final ry = rx * 0.3;
    final sx = cx + t.x * cw;
    final col = t.color;

    // العمود الضوئي
    final beamH = math.max(50.0, cw * 3.2);
    final beam = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, by),
        Offset(0, by - beamH),
        [col.withOpacity(0.55), col.withOpacity(0.0)],
      );
    canvas.drawRect(
        Rect.fromLTWH(sx - rx * 0.85, by - beamH, rx * 1.7, beamH), beam);

    // الدايرة
    canvas.drawOval(
      Rect.fromCenter(center: Offset(sx, by), width: rx * 2, height: ry * 2),
      Paint()..color = col.withOpacity(0.25 + 0.2 * pulse),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(sx, by), width: rx * 2, height: ry * 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, rx * 0.12)
        ..color = col,
    );

    // الزبون أو العلم
    final sx2 = cx + t.figX * cw;
    final fh = 0.5 * cw;
    final fw = 0.14 * cw;
    final paint = Paint();
    if (t.pickup) {
      paint.color = const Color(0xFF37474F);
      canvas.drawRect(
          Rect.fromLTWH(sx2 - fw * 0.4, by - fh * 0.4, fw * 0.8, fh * 0.4),
          paint);
      paint.color = t.shirt;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(sx2 - fw / 2, by - fh * 0.88, fw, fh * 0.5),
          Radius.circular(fw * 0.3),
        ),
        paint,
      );
      paint.color = const Color(0xFFFFCC80);
      canvas.drawCircle(Offset(sx2, by - fh * 0.96), fw * 0.32, paint);
      final wave = math.sin(g.clock * 8) * 0.5;
      paint
        ..color = t.shirt
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, fw * 0.18)
        ..strokeCap = StrokeCap.round;
      final dir = t.figX > 0 ? -1.0 : 1.0;
      canvas.drawLine(
        Offset(sx2 + dir * fw * 0.5, by - fh * 0.8),
        Offset(sx2 + dir * fw * 0.9, by - fh * (1.1 + wave * 0.25)),
        paint,
      );
    } else {
      paint
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, fw * 0.15);
      canvas.drawLine(Offset(sx2, by), Offset(sx2, by - fh * 1.6), paint);
      paint
        ..style = PaintingStyle.fill
        ..color = const Color(0xFFFF5252);
      final path = Path()
        ..moveTo(sx2, by - fh * 1.6)
        ..lineTo(sx2 + fw * 1.4, by - fh * 1.4)
        ..lineTo(sx2, by - fh * 1.2)
        ..close();
      canvas.drawPath(path, paint);
    }
  }
}
