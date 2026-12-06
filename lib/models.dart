import 'package:flutter/material.dart';

/// سواق: كل واحد له مميزات مختلفة (المضاعفات بالنسبة للسواق العادي = 1.0)
class Driver {
  final String name;
  final String desc;
  final double topSpeed; // أقصى سرعة
  final double accel; // التسارع
  final double handling; // التحكم في الدركسيون
  final double tips; // مضاعف البقشيش
  final double extraTime; // ثواني زيادة (في البداية وفي كل مشوار)
  final Color skin;
  final Color shirt;
  final Color hat;
  final bool scarf;

  const Driver({
    required this.name,
    required this.desc,
    required this.topSpeed,
    required this.accel,
    required this.handling,
    required this.tips,
    required this.extraTime,
    required this.skin,
    required this.shirt,
    required this.hat,
    this.scarf = false,
  });
}

const List<Driver> drivers = [
  Driver(
    name: 'عم سيد',
    desc: 'سواق قديم ومتوازن في كل حاجة.. اختيار آمن',
    topSpeed: 1.0,
    accel: 1.0,
    handling: 1.0,
    tips: 1.0,
    extraTime: 0,
    skin: Color(0xFFC68642),
    shirt: Color(0xFF546E7A),
    hat: Color(0xFFFFFFFF),
  ),
  Driver(
    name: 'أبو حميد',
    desc: 'سريع زي الصاروخ.. بس الدركسيون تقيل شوية',
    topSpeed: 1.2,
    accel: 1.1,
    handling: 0.8,
    tips: 1.0,
    extraTime: 0,
    skin: Color(0xFFB07D54),
    shirt: Color(0xFFB71C1C),
    hat: Color(0xFF212121),
  ),
  Driver(
    name: 'ريم',
    desc: 'شاطرة في التحكم وبتاخد بقشيش أكتر من الزباين',
    topSpeed: 1.0,
    accel: 1.05,
    handling: 1.2,
    tips: 1.5,
    extraTime: 0,
    skin: Color(0xFFFFCC9B),
    shirt: Color(0xFF7B1FA2),
    hat: Color(0xFFEC407A),
    scarf: true,
  ),
  Driver(
    name: 'كابتن توتو',
    desc: 'بياخد وقت زيادة في أول اللعبة وفي كل مشوار',
    topSpeed: 0.95,
    accel: 1.0,
    handling: 1.0,
    tips: 1.0,
    extraTime: 4,
    skin: Color(0xFFE0AC69),
    shirt: Color(0xFFF9A825),
    hat: Color(0xFF1565C0),
  ),
  Driver(
    name: 'الأسطى كيشو',
    desc: 'بيطلع من الصفر للسرعة في ثواني',
    topSpeed: 0.9,
    accel: 1.3,
    handling: 1.1,
    tips: 1.1,
    extraTime: 0,
    skin: Color(0xFFA1887F),
    shirt: Color(0xFF2E7D32),
    hat: Color(0xFFFF6F00),
  ),
];

class TukColor {
  final String name;
  final Color color;
  const TukColor(this.name, this.color);
}

const List<TukColor> tukColors = [
  TukColor('أصفر', Color(0xFFFFC107)),
  TukColor('أحمر', Color(0xFFE53935)),
  TukColor('أزرق', Color(0xFF1E88E5)),
  TukColor('أخضر', Color(0xFF43A047)),
  TukColor('برتقالي', Color(0xFFFB8C00)),
  TukColor('بنفسجي', Color(0xFF8E24AA)),
  TukColor('وردي', Color(0xFFEC407A)),
  TukColor('تركواز', Color(0xFF00ACC1)),
  TukColor('أسود', Color(0xFF37474F)),
];
