import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/aura_theme.dart';
import 'data/models/app_user.dart';
import 'data/repositories/aura_repository.dart';
import 'data/repositories/firebase_stage3_repository.dart';
import 'data/repositories/local_stage2_repository.dart';
import 'ui/admin/admin_shell.dart';
import 'ui/auth/sign_in_screen.dart';
import 'ui/customer/customer_shell.dart';
import 'ui/tailor/tailor_shell.dart';
import 'view_models/aura_app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  late final AuraRepository repo;

  if (kIsWeb) {
    repo = LocalStage2Repository();
  } else {
    await Firebase.initializeApp();
    repo = FirebaseStage3Repository(keepSampleProducts: false);
  }

  runApp(AuraWearApp(repository: repo));
}

class AuraWearApp extends StatelessWidget {
  const AuraWearApp({super.key, required this.repository});

  final AuraRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuraAppState>(
      create: (_) => AuraAppState(repository: repository),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Aura Wear',
        theme: AuraTheme.buildTheme(),
        home: const AnimatedSplashGate(),
      ),
    );
  }
}

// ===========================================================================
// SPLASH — couture crest draws itself, wordmark wipes in, then a circular
// editorial mask opens onto the app. Total ~2.6 s. Pure Flutter, no packages.
// ===========================================================================

class AnimatedSplashGate extends StatefulWidget {
  const AnimatedSplashGate({super.key});

  @override
  State<AnimatedSplashGate> createState() => _AnimatedSplashGateState();
}

class _AnimatedSplashGateState extends State<AnimatedSplashGate>
    with TickerProviderStateMixin {
  // ---- Palette (UI only) ----
  static const Color _ink = Color(0xFF0C0B0B);
  static const Color _crimson = Color(0xFF9E111E);
  static const Color _ivory = Color(0xFFFAF7F2);
  static const Color _champagneCream = Color(0xFFF3ECE1);
  static const Color _gold = Color(0xFFD4AF37);

  late final AnimationController _ctrl;
  late final AnimationController _glintCtrl;

  // Timeline, as fractions of the 2600 ms master controller.
  late final Animation<double> _markFade = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.0, 0.12, curve: Curves.easeOut),
  );
  late final Animation<double> _draw = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.0, 0.54, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _settle = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.38, 0.62, curve: Curves.easeOutBack),
  );
  late final Animation<double> _gems = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.46, 0.64, curve: Curves.easeOutBack),
  );
  late final Animation<double> _word = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.30, 0.70, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _sub = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.48, 0.76, curve: Curves.easeOut),
  );
  late final Animation<double> _stitch = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.52, 0.74, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _dot = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.64, 0.80, curve: Curves.easeOutBack),
  );
  late final Animation<double> _reveal = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.77, 1.0, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _glint = CurvedAnimation(
    parent: _glintCtrl,
    curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
  );

  bool _started = false;
  bool _reduced = false;
  bool _gateShown = false;
  bool _done = false;
  Timer? _reducedTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )
      ..addListener(_onTick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _done = true);
        }
      });
    _glintCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) {
      // Reduced motion: show the finished logo, then simply switch.
      _ctrl.value = 0.76;
      _reducedTimer = Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        setState(() {
          _gateShown = true;
          _done = true;
        });
      });
    } else {
      _ctrl.forward();
    }
  }

  void _onTick() {
    if (!_reduced && !_glintCtrl.isAnimating && _ctrl.value >= 0.62) {
      _glintCtrl.repeat();
    }
    if (!_gateShown && _ctrl.value >= 0.77) {
      _gateShown = true;
      HapticFeedback.lightImpact();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _reducedTimer?.cancel();
    _ctrl.dispose();
    _glintCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // The real app sits underneath and is revealed through the mask.
        if (_gateShown) const RoleAuthGate(key: ValueKey('role_gate')),
        if (!_done)
          AnimatedBuilder(
            key: const ValueKey('splash_layer'),
            animation: _reveal,
            builder: (context, _) => _buildSplash(context),
          ),
      ],
    );
  }

  Widget _buildSplash(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height) / 2 + 6;
    final r = _reveal.value * maxR;

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(
          clipper: _HoleClipper(r),
          clipBehavior: Clip.antiAlias,
          child: _splashBody(context, size),
        ),
        if (_reveal.value > 0)
          IgnorePointer(
            child: CustomPaint(
              size: Size.infinite,
              painter: _HoleEdgePainter(r, _reveal.value),
            ),
          ),
      ],
    );
  }

  Widget _splashBody(BuildContext context, Size size) {
    final markSize = math.min(size.width * 0.52, 190.0);

    return Scaffold(
      backgroundColor: _ivory,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.25),
            radius: 1.05,
            colors: [
              _champagneCream,
              Color(0xFFF7F1E8),
              _ivory,
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _markFade,
                  child: AnimatedBuilder(
                    animation: _settle,
                    builder: (context, child) => Transform.scale(
                      scale: 0.9 + 0.1 * _settle.value,
                      child: child,
                    ),
                    child: AuraAnimatedMark(
                      size: markSize,
                      draw: _draw,
                      gems: _gems,
                      glint: _glint,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                _wordmark(),
                const SizedBox(height: 12),
                SizedBox(
                  width: 180,
                  height: 12,
                  child: CustomPaint(
                    painter: _StitchLinePainter(stitch: _stitch, dot: _dot),
                  ),
                ),
                const SizedBox(height: 12),
                FadeTransition(
                  opacity: _sub,
                  child: Text(
                    'COUTURE & BESPOKE ATELIER',
                    textAlign: TextAlign.center,
                    style: AuraTheme.monoMd(
                      color: _crimson,
                      size: 11,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wordmark() {
    return AnimatedBuilder(
      animation: _word,
      builder: (context, _) {
        final w = _word.value.clamp(0.0, 1.0);
        final spacing = 16 + (7 - 16) * w; // tracking settles in
        return Opacity(
          opacity: (w * 1.8).clamp(0.0, 1.0),
          child: ClipRect(
            clipper: _WipeClipper(w),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.only(left: spacing),
                child: Text(
                  'AURA WEAR',
                  maxLines: 1,
                  style: AuraTheme.displayLg(color: _ink).copyWith(
                    fontSize: 32,
                    letterSpacing: spacing,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class RoleAuthGate extends StatelessWidget {
  const RoleAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuraAppState, UserRole?>((s) => s.currentRole);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      child: switch (role) {
        UserRole.admin => const AdminShell(key: ValueKey('admin_shell')),
        UserRole.tailor => const TailorShell(key: ValueKey('tailor_shell')),
        UserRole.customer =>
          const CustomerShell(key: ValueKey('customer_shell')),
        null => const SignInScreen(key: ValueKey('sign_in')),
      },
    );
  }
}

// ===========================================================================
// Reusable animated couture mark
// ===========================================================================

/// 'AW' monogram crest framed by a needle-stitch arc and diamond motifs,
/// drawn with [CustomPainter] + [PathMetric] stroke drawing.
///
/// [draw] 0→1 draws the strokes, [gems] 0→1 pops the diamonds, and [glint]
/// 0→1 sweeps a soft metallic light across the gold (outside 0..1 = no glint).
class AuraAnimatedMark extends StatelessWidget {
  const AuraAnimatedMark({
    super.key,
    this.size = 180,
    required this.draw,
    required this.gems,
    required this.glint,
  });

  /// A fully drawn, static mark (e.g. for reduced motion or other screens).
  const AuraAnimatedMark.complete({super.key, this.size = 180})
      : draw = _kOne,
        gems = _kOne,
        glint = _kZero;

  static const Animation<double> _kOne = AlwaysStoppedAnimation<double>(1.0);
  static const Animation<double> _kZero = AlwaysStoppedAnimation<double>(0.0);

  final double size;
  final Animation<double> draw;
  final Animation<double> gems;
  final Animation<double> glint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AuraMarkPainter(draw: draw, gems: gems, glint: glint),
      ),
    );
  }
}

/// A path split into contours so it can be drawn progressively (0..1).
class _Drawable {
  _Drawable(Path path)
      : metrics = path.computeMetrics().toList(),
        total = path.computeMetrics().fold<double>(0, (a, m) => a + m.length);

  final List<PathMetric> metrics;
  final double total;

  void paint(Canvas canvas, double fraction, Paint paint) {
    var remaining = fraction.clamp(0.0, 1.0) * total;
    for (final m in metrics) {
      if (remaining <= 0) break;
      final take = math.min(m.length, remaining);
      canvas.drawPath(m.extractPath(0, take), paint);
      remaining -= take;
    }
  }
}

class _MarkGeometry {
  static const Offset c = Offset(100, 100);

  // Needle-stitch arc: dashed, 330°, leaving a gap at the top for the diamond.
  static final _Drawable stitchArc = () {
    final arc = Path()
      ..addArc(
        Rect.fromCircle(center: c, radius: 92),
        -75 * math.pi / 180,
        330 * math.pi / 180,
      );
    final m = arc.computeMetrics().first;
    final dashed = Path();
    for (var d = 0.0; d < m.length; d += 9) {
      dashed.addPath(m.extractPath(d, math.min(d + 5.2, m.length)), Offset.zero);
    }
    return _Drawable(dashed);
  }();

  // Fine inner hairline ring.
  static final _Drawable innerRing = _Drawable(
    Path()..addArc(Rect.fromCircle(center: c, radius: 82), -math.pi / 2, 2 * math.pi),
  );

  // The AW monogram (A, crossbar, W, plus fine serifs), drawn in sequence.
  static final _Drawable monogram = _Drawable(
    Path()
      // A
      ..moveTo(45, 144)
      ..lineTo(73, 52)
      ..lineTo(101, 144)
      // A crossbar
      ..moveTo(55, 112)
      ..lineTo(91, 112)
      // W
      ..moveTo(99, 62)
      ..lineTo(113, 144)
      ..lineTo(127, 84)
      ..lineTo(141, 144)
      ..lineTo(155, 62)
      // serifs
      ..moveTo(37, 144)
      ..lineTo(53, 144)
      ..moveTo(93, 144)
      ..lineTo(109, 144)
      ..moveTo(91, 62)
      ..lineTo(107, 62)
      ..moveTo(147, 62)
      ..lineTo(163, 62),
  );

  // Trailing thread under the monogram, ending in a tiny loop.
  static final _Drawable thread = _Drawable(
    Path()
      ..moveTo(58, 158)
      ..cubicTo(78, 172, 98, 148, 118, 161)
      ..cubicTo(130, 168, 140, 160, 144, 154)
      ..addOval(Rect.fromCircle(center: const Offset(147, 150), radius: 3.4)),
  );
}

class _AuraMarkPainter extends CustomPainter {
  _AuraMarkPainter({
    required this.draw,
    required this.gems,
    required this.glint,
  }) : super(repaint: Listenable.merge([draw, gems, glint]));

  final Animation<double> draw;
  final Animation<double> gems;
  final Animation<double> glint;

  static const Color _crimson = Color(0xFF9E111E);
  static const Color _gold = Color(0xFFD4AF37);

  Shader _goldShader(double g) {
    const bounds = Rect.fromLTWH(0, 0, 200, 200);
    if (g <= 0 || g >= 1) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFB8922A),
          Color(0xFFE9CB63),
          Color(0xFFD4AF37),
          Color(0xFFB8922A),
        ],
      ).createShader(bounds);
    }
    final s = -0.25 + 1.5 * g;
    final a = (s - 0.14).clamp(0.0, 1.0);
    final m = s.clamp(0.0, 1.0);
    final b = (s + 0.14).clamp(0.0, 1.0);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: const [
        Color(0xFFB8922A),
        Color(0xFFE9CB63),
        Color(0xFFFFF4C9),
        Color(0xFFE9CB63),
        Color(0xFFB8922A),
      ],
      stops: [0.0, a, m, b, 1.0],
    ).createShader(bounds);
  }

  double _seg(double v, double a, double b) =>
      Curves.easeInOut.transform(((v - a) / (b - a)).clamp(0.0, 1.0));

  void _diamond(Canvas canvas, Offset p, double h, double scale, Paint fill,
      Paint stroke) {
    if (scale <= 0) return;
    final w = h * 0.64;
    final path = Path()
      ..moveTo(0, -h)
      ..lineTo(w, 0)
      ..lineTo(0, h)
      ..lineTo(-w, 0)
      ..close();
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.scale(scale);
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 200;
    canvas.save();
    canvas.scale(s);

    final d = draw.value.clamp(0.0, 1.0);
    final gRaw = gems.value;
    final g = gRaw.clamp(0.0, 1.0);
    final shader = _goldShader(glint.value);

    // Crest disc: soft crimson glow that fades in as the strokes draw.
    final disc = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF3ECE1).withValues(alpha: 0.95 * d),
          const Color(0xFFF3ECE1).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: _MarkGeometry.c, radius: 80));
    canvas.drawCircle(_MarkGeometry.c, 80, disc);

    // Fine inner ring.
    final hair = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = _gold.withValues(alpha: 0.55);
    _MarkGeometry.innerRing.paint(canvas, _seg(d, 0.05, 0.75), hair);

    // Needle-stitch arc.
    final stitchPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    _MarkGeometry.stitchArc.paint(canvas, _seg(d, 0.0, 0.7), stitchPaint);

    // Monogram strokes.
    final monoPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = shader;
    monoPaint
      ..shader = null
      ..color = _crimson;
    _MarkGeometry.monogram.paint(canvas, _seg(d, 0.25, 0.92), monoPaint);

    // Thread.
    final threadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    _MarkGeometry.thread.paint(canvas, _seg(d, 0.55, 1.0), threadPaint);

    // Diamond / thread-eye motifs pop in at the end.
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = _crimson.withValues(alpha: g);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..shader = shader;
    _diamond(canvas, const Offset(100, 8), 8.5, gRaw, fill, edge);
    _diamond(canvas, const Offset(100, 192), 4.6, gRaw, fill, edge);
    _diamond(canvas, const Offset(8, 100), 4.2, gRaw, fill, edge);
    _diamond(canvas, const Offset(192, 100), 4.2, gRaw, fill, edge);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AuraMarkPainter old) =>
      old.draw != draw || old.gems != gems || old.glint != glint;
}

/// Dashed hairline that stitches outward from the centre, with a small
/// diamond dot (and a quick glint) settling in the middle a beat later.
class _StitchLinePainter extends CustomPainter {
  _StitchLinePainter({required this.stitch, required this.dot})
      : super(repaint: Listenable.merge([stitch, dot]));

  final Animation<double> stitch;
  final Animation<double> dot;

  static const Color _gold = Color(0xFFD4AF37);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final p = stitch.value.clamp(0.0, 1.0);

    final line = Paint()
      ..color = _gold.withValues(alpha: 0.85)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    const start = 10.0;
    final maxLen = cx - start;
    final reach = maxLen * p;
    for (var x = 0.0; x < reach; x += 9) {
      final end = math.min(x + 5, reach);
      canvas.drawLine(
        Offset(cx + start + x, cy),
        Offset(cx + start + end, cy),
        line,
      );
      canvas.drawLine(
        Offset(cx - start - x, cy),
        Offset(cx - start - end, cy),
        line,
      );
    }

    final dv = dot.value;
    if (dv > 0) {
      final dc = dv.clamp(0.0, 1.0);
      // Quick glint flash.
      canvas.drawCircle(
        Offset(cx, cy),
        3 + 9 * dc,
        Paint()..color = const Color(0xFFFFF4C9).withValues(alpha: 0.35 * (1 - dc)),
      );
      final h = 4.0 * dv;
      final path = Path()
        ..moveTo(cx, cy - h)
        ..lineTo(cx + h * 0.7, cy)
        ..lineTo(cx, cy + h)
        ..lineTo(cx - h * 0.7, cy)
        ..close();
      canvas.drawPath(path, Paint()..color = _gold);
    }
  }

  @override
  bool shouldRepaint(covariant _StitchLinePainter old) =>
      old.stitch != stitch || old.dot != dot;
}

/// Reveals its child left-to-right (the wordmark wipe).
class _WipeClipper extends CustomClipper<Rect> {
  _WipeClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(covariant _WipeClipper old) => old.fraction != fraction;
}

/// Everything except a circle in the centre: the splash with an expanding hole.
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper(this.radius);

  final double radius;

  @override
  Path getClip(Size size) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: radius));
  }

  @override
  bool shouldReclip(covariant _HoleClipper old) => old.radius != radius;
}

/// A fine gold edge that rides the expanding circle and fades as it opens.
class _HoleEdgePainter extends CustomPainter {
  _HoleEdgePainter(this.radius, this.t);

  final double radius;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final alpha = (1 - t).clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFFD4AF37).withValues(alpha: 0.9 * alpha),
    );
    canvas.drawCircle(
      center,
      radius + 6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFF9E111E).withValues(alpha: 0.8 * alpha),
    );
  }

  @override
  bool shouldRepaint(covariant _HoleEdgePainter old) =>
      old.radius != radius || old.t != t;
}