import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';

// ثوابت الطريق (Pseudo-3D)
const double segLen = 200; // طول القطعة
const double roadW = 1000; // نص عرض الطريق
const double camH = 1000; // ارتفاع الكاميرا
const double camDepth = 0.84; // عمق الكاميرا
const int drawDist = 150; // عدد القطع المرسومة
const double playerOffsetZ = 1050; // مكان التوكتوك قدام الكاميرا
const double baseMax = 9000; // أقصى سرعة أساسية

/// انحناءة الطريق عند قطعة رقم i
double curveAt(int i) => 1.6 * sin(i * 0.018) + 1.0 * sin(i * 0.0063 + 1.3);

enum PropKind { building, palm, tree, stall }

class Prop {
  final double z, x, w, h;
  final PropKind kind;
  final Color color, color2;
  final int seed;
  Prop({
    required this.z,
    required this.x,
    required this.w,
    required this.h,
    required this.kind,
    required this.color,
    required this.color2,
    required this.seed,
  });
}

class Car {
  double z;
  final double x, speed;
  final Color color;
  final int kind; // 0 عربية ملاكي، 1 ميكروباص
  Car(this.z, this.x, this.speed, this.color, this.kind);
}

/// دايرة الركوب أو النزول
class Spot {
  final double z, x, figX;
  final bool pickup;
  final Color color, shirt;
  const Spot({
    required this.z,
    required this.x,
    required this.figX,
    required this.pickup,
    required this.color,
    required this.shirt,
  });
}

const List<Color> _carColors = [
  Color(0xFFEEEEEE),
  Color(0xFFB71C1C),
  Color(0xFF1565C0),
  Color(0xFF757575),
  Color(0xFF2E7D32),
  Color(0xFFFFFFFF),
  Color(0xFF6D4C41),
];

const List<Color> _shirts = [
  Color(0xFF1E88E5),
  Color(0xFFE53935),
  Color(0xFF8E24AA),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
];

const List<Color> _palette = [
  Color(0xFFE0C9A6),
  Color(0xFFD7CCC8),
  Color(0xFFFFCC80),
  Color(0xFFB0BEC5),
  Color(0xFFF8BBD0),
  Color(0xFFC5E1A5),
  Color(0xFFFFF59D),
];

class Game {
  final Driver driver;
  final Color tukColor;
  final Random rnd = Random();

  double pos = 0; // مكان الكاميرا على الطريق
  double speed = 0;
  double playerX = 0; // -1 يسار الطريق .. +1 يمين الطريق
  double steer = 0;
  double clock = 0;
  double time = 45;
  int money = 0;
  int trips = 0;
  bool over = false;
  bool hasPassenger = false;
  Spot? target;
  double tripDist = 0;
  double tipTime = 0;
  String? message;
  double messageTimer = 0;
  double invuln = 0;
  double shake = 0;
  double nextPropZ = 0;

  final List<Prop> props = [];
  final List<Car> cars = [];

  VoidCallback? onCrash;
  VoidCallback? onScore;

  Game(this.driver, this.tukColor) {
    time += driver.extraTime * 2;
    _spawnProps();
    for (int i = 0; i < 14; i++) {
      _spawnCar(initial: true);
    }
    target = _newPickup(playerZ + 20000);
  }

  double get maxSpeed => baseMax * driver.topSpeed;
  double get playerZ => pos + playerOffsetZ;
  double get targetDistM =>
      target == null ? 0 : max(0.0, (target!.z - playerZ) / 100);
  double get kmh => speed / baseMax * 120;

  void _say(String m, double sec) {
    message = m;
    messageTimer = sec;
  }

  Spot _newPickup(double z) {
    final side = rnd.nextBool() ? 1.0 : -1.0;
    return Spot(
      z: z,
      x: side * 0.66,
      figX: side * 1.2,
      pickup: true,
      color: const Color(0xFF00E676),
      shirt: _shirts[rnd.nextInt(_shirts.length)],
    );
  }

  void _spawnCar({bool initial = false}) {
    const lanes = [-0.66, 0.0, 0.66];
    final z = initial
        ? playerZ + 4000 + rnd.nextDouble() * 26000
        : playerZ + drawDist * segLen + 500 + rnd.nextDouble() * 6000;
    final x = lanes[rnd.nextInt(3)];
    for (final c in cars) {
      if ((c.x - x).abs() < 0.1 && (c.z - z).abs() < 2500) return;
    }
    final kind = rnd.nextInt(4) == 0 ? 1 : 0;
    cars.add(Car(
      z,
      x,
      baseMax * (0.16 + rnd.nextDouble() * 0.3),
      _carColors[rnd.nextInt(_carColors.length)],
      kind,
    ));
  }

  Prop _makeProp(double z, double side) {
    final r = rnd.nextDouble();
    final seed = rnd.nextInt(1000);
    final base = _palette[rnd.nextInt(_palette.length)];
    if (r < 0.5) {
      final w = 1.0 + rnd.nextDouble() * 0.8;
      return Prop(
        z: z,
        x: side * (1.75 + w / 2 + rnd.nextDouble() * 0.4),
        w: w,
        h: 1.8 + rnd.nextDouble() * 2.7,
        kind: PropKind.building,
        color: base,
        color2: const Color(0xFF6D4C41),
        seed: seed,
      );
    } else if (r < 0.75) {
      return Prop(
        z: z,
        x: side * (1.7 + rnd.nextDouble() * 0.8),
        w: 0.6,
        h: 1.5 + rnd.nextDouble() * 0.6,
        kind: PropKind.palm,
        color: base,
        color2: base,
        seed: seed,
      );
    } else if (r < 0.9) {
      return Prop(
        z: z,
        x: side * (1.7 + rnd.nextDouble() * 0.8),
        w: 0.55,
        h: 0.75,
        kind: PropKind.tree,
        color: base,
        color2: base,
        seed: seed,
      );
    } else {
      return Prop(
        z: z,
        x: side * (1.95 + rnd.nextDouble() * 0.4),
        w: 0.7,
        h: 0.5,
        kind: PropKind.stall,
        color: base,
        color2: _shirts[seed % _shirts.length],
        seed: seed,
      );
    }
  }

  void _spawnProps() {
    final limit = pos + (drawDist + 15) * segLen;
    while (nextPropZ < limit) {
      for (final side in const [-1.0, 1.0]) {
        if (rnd.nextDouble() < 0.9) {
          props.add(_makeProp(nextPropZ + rnd.nextDouble() * 300, side));
        }
      }
      nextPropZ += 900 + rnd.nextDouble() * 600;
    }
    props.removeWhere((p) => p.z < pos - 600);
  }

  void update(double dt, bool left, bool right, bool gas, bool brake) {
    if (dt <= 0) return;
    dt = min(dt, 0.05);
    clock += dt;
    if (over) return;

    if (messageTimer > 0) {
      messageTimer -= dt;
      if (messageTimer <= 0) message = null;
    }
    if (invuln > 0) invuln -= dt;
    if (shake > 0) shake = max(0.0, shake - dt);

    time -= dt;
    if (time <= 0) {
      time = 0;
      over = true;
      return;
    }
    if (hasPassenger) tipTime -= dt;

    final maxSp = maxSpeed;
    final sp = (speed / maxSp).clamp(0.0, 1.0).toDouble();
    final prevZ = playerZ;
    final seg = (playerZ / segLen).floor();

    // التوجيه
    final dir = (left ? -1.0 : 0.0) + (right ? 1.0 : 0.0);
    steer += (dir - steer) * min(1.0, dt * 10);
    final dx = dt * 2.2 * sp;
    playerX += steer * dx * driver.handling;
    playerX -= dx * sp * curveAt(seg) * 0.4;

    // السرعة
    if (brake) {
      speed -= maxSp * 0.9 * dt;
    } else if (gas) {
      speed += maxSp / (4.0 / driver.accel) * dt;
    } else {
      speed -= maxSp / 6.0 * dt;
    }
    // برة الطريق
    if (playerX < -1.05 || playerX > 1.05) {
      if (speed > maxSp * 0.3) speed -= maxSp * 0.6 * dt;
      shake = max(shake, 0.08);
    }
    playerX = playerX.clamp(-1.5, 1.5).toDouble();
    speed = speed.clamp(0.0, maxSp).toDouble();
    pos += speed * dt;

    // العربيات
    for (final c in cars) {
      c.z += c.speed * dt;
    }
    cars.removeWhere((c) => c.z < pos - 1500);
    if (cars.length < 14) _spawnCar();
    _spawnProps();

    // تصادم
    final pz = playerZ;
    if (invuln <= 0) {
      for (final c in cars) {
        final dz = c.z - pz;
        final lim = c.kind == 1 ? 0.52 : 0.46;
        if (dz.abs() < 500 && (c.x - playerX).abs() < lim) {
          speed = min(speed, c.speed * 0.6);
          invuln = 1.2;
          shake = 0.5;
          time = max(0.5, time - 2);
          playerX += (playerX >= c.x ? 1 : -1) * 0.3;
          c.z += 1200;
          _say('اصطدام! -2 ثانية', 1.2);
          onCrash?.call();
          break;
        }
      }
    }

    // الزبون / الوجهة
    final t = target;
    if (t != null) {
      final crossed = prevZ < t.z && pz >= t.z;
      final near = (pz - t.z).abs() < 350;
      final lat = (playerX - t.x).abs();
      if ((crossed || near) && lat < 0.5) {
        _arrive(t);
      } else if (pz > t.z + 700) {
        _miss(t);
      }
    }
  }

  void _arrive(Spot t) {
    if (t.pickup) {
      hasPassenger = true;
      final side = rnd.nextBool() ? 1.0 : -1.0;
      final dist = 50000 + rnd.nextDouble() * 70000;
      tripDist = dist / 100; // متر
      tipTime = tripDist / (maxSpeed / 100 * 0.75);
      target = Spot(
        z: t.z + dist,
        x: side * 0.66,
        figX: side * 1.2,
        pickup: false,
        color: const Color(0xFFFF5252),
        shirt: Colors.white,
      );
      _say('ركب الزبون! وصّله للعلامة الحمرا', 2.0);
    } else {
      final fare = (15 + tripDist * 0.06).round();
      final tip = (max(0.0, tipTime) * 3 * driver.tips).round();
      money += fare + tip;
      trips++;
      time += 10 + driver.extraTime;
      hasPassenger = false;
      _say(
        tip > 0 ? '+${fare + tip} جنيه (بقشيش $tip)' : '+$fare جنيه',
        2.2,
      );
      target = _newPickup(playerZ + 18000 + rnd.nextDouble() * 20000);
      onScore?.call();
    }
  }

  void _miss(Spot t) {
    if (t.pickup) {
      _say('فاتك الزبون!', 1.6);
      target = _newPickup(playerZ + 15000 + rnd.nextDouble() * 20000);
    } else {
      time = max(0.5, time - 4);
      _say('فاتك المكان! -4 ثواني', 1.8);
      target = Spot(
        z: playerZ + 15000 + rnd.nextDouble() * 15000,
        x: t.x,
        figX: t.figX,
        pickup: false,
        color: t.color,
        shirt: t.shirt,
      );
    }
  }
}

