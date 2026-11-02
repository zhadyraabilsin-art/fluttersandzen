import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const ZenGardenApp());
}

class ZenGardenApp extends StatelessWidget {
  const ZenGardenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zen Sand Garden Studio',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6B705C),
        scaffoldBackgroundColor: const Color(0xFFF4F1EA),
      ),
      home: const ZenGardenScreen(),
    );
  }
}

class _RakeStroke {
  final List<Offset> points;
  final int teethCount;

  const _RakeStroke({required this.points, required this.teethCount});
}

class _GardenStone {
  Offset normPos;
  final double radius;
  final Color color;

  _GardenStone({
    required this.normPos,
    required this.radius,
    required this.color,
  });
}

class ZenGardenScreen extends StatefulWidget {
  const ZenGardenScreen({super.key});

  @override
  State<ZenGardenScreen> createState() => _ZenGardenScreenState();
}

class _ZenGardenScreenState extends State<ZenGardenScreen> {
  final List<_RakeStroke> _strokes = [];
  List<Offset> _activePoints = [];
  int _teethCount = 5;
  bool _showRipples = true;

  final List<_GardenStone> _stones = [
    _GardenStone(
      normPos: const Offset(0.32, 0.36),
      radius: 28,
      color: const Color(0xFF5C5B57),
    ),
    _GardenStone(
      normPos: const Offset(0.70, 0.64),
      radius: 22,
      color: const Color(0xFF6E6C65),
    ),
    _GardenStone(
      normPos: const Offset(0.26, 0.72),
      radius: 16,
      color: const Color(0xFF4F5D4E),
    ),
  ];

  void _smoothSand() {
    setState(() {
      _strokes.clear();
      _activePoints.clear();
    });
  }

  void _shuffleStones() {
    final rng = Random();
    setState(() {
      for (final s in _stones) {
        s.normPos = Offset(
          0.2 + rng.nextDouble() * 0.6,
          0.2 + rng.nextDouble() * 0.6,
        );
      }
      _strokes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Zen Sand Garden',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF33352E),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _shuffleStones,
            icon: const Icon(
              Icons.landscape_outlined,
              color: Color(0xFF33352E),
            ),
            tooltip: 'Rearrange Stones',
          ),
          IconButton(
            onPressed: _smoothSand,
            icon: const Icon(Icons.waves, color: Color(0xFF33352E)),
            tooltip: 'Smooth Sand',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 3, label: Text('3 Teeth')),
                    ButtonSegment(value: 5, label: Text('5 Teeth')),
                    ButtonSegment(value: 7, label: Text('7 Teeth')),
                  ],
                  selected: {_teethCount},
                  onSelectionChanged: (s) =>
                      setState(() => _teethCount = s.first),
                ),
                FilterChip(
                  label: const Text('Stone Ripples'),
                  selected: _showRipples,
                  onSelected: (v) => setState(() => _showRipples = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GestureDetector(
                onPanStart: (d) {
                  setState(() {
                    _activePoints = [d.localPosition];
                  });
                },
                onPanUpdate: (d) {
                  setState(() {
                    _activePoints.add(d.localPosition);
                  });
                },
                onPanEnd: (_) {
                  if (_activePoints.length > 1) {
                    setState(() {
                      _strokes.add(
                        _RakeStroke(
                          points: List<Offset>.from(_activePoints),
                          teethCount: _teethCount,
                        ),
                      );
                      _activePoints = [];
                    });
                  }
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAE4D7),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: const Color(0xFF8C7A6B),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        CustomPaint(
                          painter: _SandGardenPainter(
                            strokes: _strokes,
                            activePoints: _activePoints,
                            activeTeeth: _teethCount,
                            stones: _stones,
                            showRipples: _showRipples,
                          ),
                          size: Size.infinite,
                        ),
                        if (_strokes.isEmpty && _activePoints.isEmpty)
                          const Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Text(
                                'Drag your finger gently to rake patterns in the sand',
                                style: TextStyle(
                                  color: Color(0xFF7D7668),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SandGardenPainter extends CustomPainter {
  final List<_RakeStroke> strokes;
  final List<Offset> activePoints;
  final int activeTeeth;
  final List<_GardenStone> stones;
  final bool showRipples;

  _SandGardenPainter({
    required this.strokes,
    required this.activePoints,
    required this.activeTeeth,
    required this.stones,
    required this.showRipples,
  });

  void _drawParallelRake(Canvas canvas, List<Offset> pts, int teeth) {
    if (pts.length < 2) return;
    const spacing = 5.5;
    final half = (teeth - 1) / 2.0;

    final shadowPaint = Paint()
      ..color = const Color(0xFFC9C0AE)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final highlightPaint = Paint()
      ..color = const Color(0xFFFDFBF7)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int t = 0; t < teeth; t++) {
      final offsetDist = (t - half) * spacing;
      final groovePath = Path();
      final ridgePath = Path();

      for (int i = 0; i < pts.length; i++) {
        final curr = pts[i];
        final prev = i > 0 ? pts[i - 1] : pts[i];
        final next = i < pts.length - 1 ? pts[i + 1] : pts[i];
        final tangent = next - prev;
        final len = tangent.distance;
        final normal = len > 0.001
            ? Offset(-tangent.dy / len, tangent.dx / len)
            : const Offset(0, 1);

        final p = curr + normal * offsetDist;
        if (i == 0) {
          groovePath.moveTo(p.dx, p.dy);
          ridgePath.moveTo(p.dx + 1.2, p.dy + 1.2);
        } else {
          groovePath.lineTo(p.dx, p.dy);
          ridgePath.lineTo(p.dx + 1.2, p.dy + 1.2);
        }
      }

      canvas.drawPath(groovePath, shadowPaint);
      canvas.drawPath(ridgePath, highlightPaint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle sand grain dots
    final grainPaint = Paint()..color = const Color(0xFFD5CCB9);
    for (int i = 0; i < 120; i++) {
      final gx = ((i * 73) % 100) / 100.0 * size.width;
      final gy = ((i * 137) % 100) / 100.0 * size.height;
      canvas.drawCircle(Offset(gx, gy), 1.0, grainPaint);
    }

    // Concentric ripples around stones
    if (showRipples) {
      for (final s in stones) {
        final center = Offset(
          s.normPos.dx * size.width,
          s.normPos.dy * size.height,
        );
        for (int ring = 1; ring <= 4; ring++) {
          canvas.drawCircle(
            center,
            s.radius + ring * 8.0,
            Paint()
              ..color = const Color(0xFFC9C0AE)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      }
    }

    // Completed & active rake paths
    for (final st in strokes) {
      _drawParallelRake(canvas, st.points, st.teethCount);
    }
    _drawParallelRake(canvas, activePoints, activeTeeth);

    // Draw garden stones on top
    for (final s in stones) {
      final center = Offset(
        s.normPos.dx * size.width,
        s.normPos.dy * size.height,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center + const Offset(3, 4),
          width: s.radius * 2.1,
          height: s.radius * 1.75,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.14),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: s.radius * 2.1,
          height: s.radius * 1.75,
        ),
        Paint()..color = s.color,
      );
      // Small moss patch on stone
      canvas.drawCircle(
        center + Offset(-s.radius * 0.25, -s.radius * 0.2),
        s.radius * 0.35,
        Paint()..color = const Color(0xFF6B8E55).withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SandGardenPainter oldDelegate) => true;
}
