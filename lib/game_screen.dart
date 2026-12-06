import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game.dart';
import 'models.dart';
import 'painters.dart';

class GameScreen extends StatefulWidget {
  final Driver driver;
  final TukColor tuk;
  const GameScreen({super.key, required this.driver, required this.tuk});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late Game game;
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  bool left = false, right = false, gas = false, brake = false;
  bool paused = false;
  bool saved = false;
  bool newRecord = false;
  int best = 0;

  @override
  void initState() {
    super.initState();
    _newGame();
    _ticker = createTicker(_onTick)..start();
    _loadBest();
  }

  void _newGame() {
    final g = Game(widget.driver, widget.tuk.color);
    g.onCrash = () {
      HapticFeedback.heavyImpact();
    };
    g.onScore = () {
      HapticFeedback.lightImpact();
    };
    game = g;
    saved = false;
    newRecord = false;
  }

  Future<void> _loadBest() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() => best = sp.getInt('best') ?? 0);
    } catch (_) {}
  }

  Future<void> _saveBest() async {
    newRecord = game.money > best;
    if (newRecord) best = game.money;
    try {
      final sp = await SharedPreferences.getInstance();
      final old = sp.getInt('best') ?? 0;
      if (game.money > old) await sp.setInt('best', game.money);
    } catch (_) {}
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1000000.0;
    _last = elapsed;
    if (!paused) game.update(dt, left, right, gas, brake);
    if (game.over && !saved) {
      saved = true;
      _saveBest();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _restart() {
    setState(() {
      _newGame();
      paused = false;
      left = right = gas = brake = false;
    });
  }

  Widget _chip(IconData icon, String text, {Color color = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, Color color, double size, ValueChanged<bool> set) {
    return Listener(
      onPointerDown: (_) => set(true),
      onPointerUp: (_) => set(false),
      onPointerCancel: (_) => set(false),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.55),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white70, width: 3),
        ),
        child: Icon(icon, size: size * 0.5, color: Colors.white),
      ),
    );
  }

  Widget _panel(String title, List<Widget> children) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF263238),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber),
              ),
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final k = (width / 400).clamp(0.75, 1.1).toDouble();
    final m = game.targetDistM.round();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: GamePainter(game))),

          // الشريط العلوي
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _chip(Icons.timer, '${game.time.ceil()}',
                          color: game.time < 10
                              ? Colors.redAccent
                              : Colors.white),
                      const SizedBox(width: 8),
                      _chip(Icons.payments, '${game.money} جنيه',
                          color: Colors.amberAccent),
                      const SizedBox(width: 8),
                      _chip(Icons.person, '${game.trips}'),
                      const Spacer(),
                      IconButton(
                        onPressed: () => setState(() => paused = true),
                        icon: const Icon(Icons.pause_circle_filled,
                            size: 38, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: game.hasPassenger
                          ? const Color(0xCCD32F2F)
                          : const Color(0xCC2E7D32),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      game.hasPassenger
                          ? '🏁 وصّل الزبون للعلامة الحمرا — $m متر'
                          : '🧍 روح للزبون عند الدايرة الخضرا — $m متر',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                  ),
                  if (game.message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            game.message!,
                            style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 20),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // أزرار التحكم
          Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              children: [
                Positioned(
                  left: 10,
                  bottom: 16,
                  child: Row(
                    children: [
                      _btn(Icons.arrow_back, Colors.blueGrey, 76 * k,
                          (v) => left = v),
                      SizedBox(width: 10 * k),
                      _btn(Icons.arrow_forward, Colors.blueGrey, 76 * k,
                          (v) => right = v),
                    ],
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _btn(Icons.stop, Colors.red, 68 * k, (v) => brake = v),
                      SizedBox(width: 10 * k),
                      _btn(Icons.keyboard_double_arrow_up, Colors.green,
                          92 * k, (v) => gas = v),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (paused)
            _panel('إيقاف مؤقت', [
              FilledButton(
                onPressed: () => setState(() => paused = false),
                child: const Text('كمّل'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _restart,
                child: const Text('ابدأ من الأول'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('القائمة'),
              ),
            ]),

          if (game.over)
            _panel('خلص الوقت!', [
              Text('💰 ${game.money} جنيه',
                  style: const TextStyle(fontSize: 24, color: Colors.white)),
              const SizedBox(height: 6),
              Text('🧍 ${game.trips} مشوار',
                  style: const TextStyle(fontSize: 18, color: Colors.white70)),
              const SizedBox(height: 6),
              Text(
                newRecord ? '🏆 رقم قياسي جديد!' : 'أحسن رقم: $best جنيه',
                style: const TextStyle(fontSize: 16, color: Colors.amberAccent),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _restart,
                child: const Text('العب تاني'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('القائمة'),
              ),
            ]),
        ],
      ),
    );
  }
}
