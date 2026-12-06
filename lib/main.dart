import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';
import 'models.dart';
import 'painters.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const TukTukApp());
}

class TukTukApp extends StatelessWidget {
  const TukTukApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'كريزي توكتوك',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFFB300),
        brightness: Brightness.dark,
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const MenuScreen(),
    );
  }
}

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int driverIdx = 0;
  int colorIdx = 0;
  int best = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        driverIdx = (sp.getInt('driver') ?? 0).clamp(0, drivers.length - 1).toInt();
        colorIdx = (sp.getInt('color') ?? 0).clamp(0, tukColors.length - 1).toInt();
        best = sp.getInt('best') ?? 0;
      });
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setInt('driver', driverIdx);
      await sp.setInt('color', colorIdx);
    } catch (_) {}
  }

  Future<void> _play() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          driver: drivers[driverIdx],
          tuk: tukColors[colorIdx],
        ),
      ),
    );
    _load();
  }

  Widget _stat(String label, double v, Color c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v.clamp(0.0, 1.0).toDouble(),
                minHeight: 8,
                color: c,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = drivers[driverIdx];
    final tc = tukColors[colorIdx];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF4A148C)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'كريزي توكتوك',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'وصّل الزباين بسرعة قبل ما الوقت يخلص!',
                  style: TextStyle(fontSize: 15, color: Colors.white70),
                ),
                SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: CustomPaint(painter: TukPreviewPainter(d, tc.color)),
                ),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('اختار السواق',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: drivers.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final sel = i == driverIdx;
                      return GestureDetector(
                        onTap: () {
                          setState(() => driverIdx = i);
                          _save();
                        },
                        child: Container(
                          width: 84,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: sel ? Colors.white24 : Colors.white10,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: sel ? Colors.amber : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                width: 54,
                                height: 54,
                                child: CustomPaint(
                                    painter: DriverAvatarPainter(drivers[i])),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                drivers[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.desc,
                          style: const TextStyle(
                              fontSize: 14, color: Colors.amberAccent)),
                      const SizedBox(height: 8),
                      _stat('السرعة', (d.topSpeed - 0.6) / 0.7, Colors.redAccent),
                      _stat('التسارع', (d.accel - 0.6) / 0.8, Colors.orangeAccent),
                      _stat('التحكم', (d.handling - 0.5) / 0.8, Colors.lightBlueAccent),
                      _stat('البقشيش', (d.tips - 0.5) / 1.2, Colors.greenAccent),
                      _stat('الوقت', d.extraTime / 6, Colors.purpleAccent),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('لون التوكتوك: ${tc.name}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (int i = 0; i < tukColors.length; i++)
                      GestureDetector(
                        onTap: () {
                          setState(() => colorIdx = i);
                          _save();
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: tukColors[i].color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: i == colorIdx
                                  ? Colors.white
                                  : Colors.white24,
                              width: i == colorIdx ? 4 : 2,
                            ),
                          ),
                          child: i == colorIdx
                              ? const Icon(Icons.check,
                                  color: Colors.white, size: 20)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: _play,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('ابدأ اللعب',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 10),
                Text('🏆 أحسن رقم: $best جنيه',
                    style: const TextStyle(
                        fontSize: 16, color: Colors.amberAccent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
