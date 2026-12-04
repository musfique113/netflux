import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class NetfluxSplashScreen extends StatefulWidget {
  const NetfluxSplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 3400),
    this.haptics = true,
  });

  final VoidCallback onFinished;
  final Duration duration;
  final bool haptics;

  @override
  State<NetfluxSplashScreen> createState() => _NetfluxSplashScreenState();
}

class _NetfluxSplashScreenState extends State<NetfluxSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _buzzed = false;
  bool _started = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addListener(_onTick)
      ..addStatusListener(_onStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else if (!_started && !_finished) {
      _started = true;
      _controller.forward();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _finish();
    }
  }

  void _finish() {
    if (!mounted || _finished) return;
    _finished = true;
    widget.onFinished();
  }

  void _onTick() {
    final bool mobile =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!_buzzed && widget.haptics && mobile && _controller.value >= 0.64) {
      _buzzed = true;
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Semantics(
        label: 'Netflux is starting',
        child: SizedBox.expand(
          child: ClipRect(
            child: CustomPaint(painter: _NetfluxPainter(_controller)),
          ),
        ),
      ),
    );
  }
}

class _Streak {
  const _Streak({
    required this.x,
    required this.w,
    required this.len,
    required this.delay,
    required this.color,
  });
  final double x;
  final double w;
  final double len;
  final double delay;
  final Color color;
}

class _NetfluxPainter extends CustomPainter {
  _NetfluxPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  static const double _w = 219;
  static const double _h = 240;
  static const Color _red = AppColors.accent;
  static const Color _bg = AppColors.background;
  static const Rect _leftBar = Rect.fromLTRB(0, 0, 56, 240);
  static const Rect _rightBar = Rect.fromLTRB(163, 0, 219, 240);
  static const Offset _tri = Offset(159.33, 189.67);

  static final Path _diag = Path()
    ..moveTo(56, 0)
    ..lineTo(106, 0)
    ..lineTo(219, 240)
    ..lineTo(163, 240)
    ..close();

  static final Path _triPath = Path()
    ..moveTo(149, 173)
    ..lineTo(149, 206)
    ..lineTo(180, 190)
    ..close();

  static final List<_Streak> _streaks = _buildStreaks();

  static List<_Streak> _buildStreaks() {
    final r = math.Random(11);
    const colors = [
      AppColors.accent,
      AppColors.accent,
      AppColors.accent,
      Color(0xFFFF4D2E),
      Color(0xFFFF7A1A),
      Color(0xFFD6336C),
      Color(0xFF4F7CFF),
    ];
    return List.generate(64, (_) {
      final g = (r.nextDouble() + r.nextDouble() + r.nextDouble()) / 1.5 - 1;
      return _Streak(
        x: g,
        w: 0.8 + r.nextDouble() * 2.4,
        len: r.nextDouble(),
        delay: r.nextDouble() * 0.05,
        color: colors[r.nextInt(colors.length)],
      );
    });
  }

  double _seg(double time, double a, double b, [Curve curve = Curves.linear]) {
    final r = ((time - a) / (b - a)).clamp(0.0, 1.0).toDouble();
    return curve.transform(r);
  }

  Color _c(Color c, double o) =>
      c.withValues(alpha: (c.a * o).clamp(0.0, 1.0).toDouble());

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final center = size.center(Offset.zero);

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(center, size.longestSide * 0.7, const [
          Color(0xFF1B1B1B),
          Color(0xFF0D0D0D),
        ]),
    );

    final push = 0.88 + 0.12 * _seg(v, 0, 0.8, Curves.easeOutCubic);
    double zoomAt(double time) =>
        1 + _seg(time, 0.80, 0.97, Curves.easeInCubic) * 17;

    if (v > 0.80) {
      for (var k = 4; k >= 1; k--) {
        final tt = v - k * 0.010;
        _drawLogo(
          canvas,
          size,
          tt,
          push * zoomAt(tt),
          0.22 * (5 - k) / 4,
          BlendMode.plus,
          false,
        );
      }
    }
    _drawLogo(canvas, size, v, push * zoomAt(v), 1, BlendMode.srcOver, true);

    _drawStreaks(canvas, size, v);

    final fade = _seg(v, 0.95, 1.0);
    if (fade > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = _bg.withValues(alpha: fade),
      );
    }
  }

  void _bar(Canvas canvas, double x, double dy, double o, BlendMode bm) {
    if (o <= 0) return;
    final paint = Paint()
      ..blendMode = bm
      ..shader = ui.Gradient.linear(
        Offset(x, 0),
        Offset(x + 56, 0),
        [
          _c(const Color(0xFFB0060E), o),
          _c(_red, o),
          _c(const Color(0xFFC4070F), o),
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(x, dy, 56, _h), paint);
  }

  void _drawLogo(
    Canvas canvas,
    Size size,
    double tt,
    double scale,
    double o,
    BlendMode bm,
    bool main,
  ) {
    final k = size.shortestSide * 0.34 / _w;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale * k);
    canvas.translate(-_w / 2, -_h / 2);

    final lp = _seg(tt, 0.04, 0.40, Curves.easeOutQuart);
    final rp = _seg(tt, 0.10, 0.44, Curves.easeOutQuart);
    final diag = _seg(tt, 0.34, 0.58, Curves.easeInOutCubic);

    if (main) {
      final glow = _seg(tt, 0.40, 0.70) * (1 - _seg(tt, 0.90, 0.98));
      if (glow > 0) {
        const c = Offset(_w / 2, _h / 2);
        canvas.drawCircle(
          c,
          200,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(c, 200, [
              _red.withValues(alpha: 0.30 * glow),
              _red.withValues(alpha: 0),
            ]),
        );
      }
    }

    if (main && (lp < 0.999 || rp < 0.999)) {
      for (var j = 3; j >= 1; j--) {
        final a = 0.10 * (4 - j);
        final lj = _seg(tt - j * 0.012, 0.04, 0.40, Curves.easeOutQuart);
        final rj = _seg(tt - j * 0.012, 0.10, 0.44, Curves.easeOutQuart);
        _bar(canvas, 0, -(1 - lj) * 420, a * math.min(1.0, lj * 4), bm);
        _bar(canvas, 163, (1 - rj) * 420, a * math.min(1.0, rj * 4), bm);
      }
    }

    _bar(canvas, 0, -(1 - lp) * 420, math.min(1.0, lp * 4) * o, bm);
    _bar(canvas, 163, (1 - rp) * 420, math.min(1.0, rp * 4) * o, bm);

    if (diag > 0) {
      if (main) {
        canvas.save();
        canvas.clipPath(
          Path()
            ..addRect(_leftBar)
            ..addRect(_rightBar),
        );
        canvas.clipRect(Rect.fromLTWH(0, 0, _w, _h * diag));
        canvas.drawPath(
          _diag.shift(const Offset(-5, 0)),
          Paint()
            ..color = Colors.black.withValues(alpha: 0.5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
        canvas.restore();
      }

      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, _w, _h * diag));
      canvas.drawPath(
        _diag,
        Paint()
          ..blendMode = bm
          ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, _h), [
            _c(const Color(0xFFC20B14), o),
            _c(const Color(0xFF86050B), o),
          ]),
      );
      if (main) {
        canvas.clipPath(_diag);

        final edge = diag < 1 ? math.sin(diag * math.pi) : 0.0;
        if (edge > 0) {
          canvas.drawRect(
            Rect.fromLTWH(0, _h * diag - 4, _w, 8),
            Paint()
              ..color = AppColors.primaryText.withValues(alpha: 0.55 * edge)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
          );
        }

        canvas.drawLine(
          const Offset(56, 0),
          const Offset(163, 240),
          Paint()
            ..color = AppColors.primaryText.withValues(alpha: 0.10)
            ..strokeWidth = 1.2,
        );
      }
      canvas.restore();
    }

    if (main) {
      const xs = [6.0, 39.92, 169.2, 203.12];
      final cut = Paint()..color = _bg;
      for (var i = 0; i < 9; i++) {
        final s = 0.50 + i * 0.012;
        final a = _seg(tt, s, s + 0.08, Curves.easeOutBack);
        if (a <= 0) continue;
        for (final x in xs) {
          final cx = x + 5;
          final cy = 8.0 + i * 26 + 5;
          final half = 5 * a;
          canvas.drawRect(
            Rect.fromLTRB(cx - half, cy - half, cx + half, cy + half),
            cut,
          );
        }
      }
    }

    final pop = _seg(tt, 0.62, 0.76, Curves.easeOutBack);
    if (pop > 0) {
      if (main) {
        canvas.drawCircle(
          _tri,
          18 * pop,
          Paint()
            ..color = AppColors.primaryText.withValues(
              alpha: 0.28 * pop.clamp(0.0, 1.0).toDouble(),
            )
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
        final ring = _seg(tt, 0.64, 0.88, Curves.easeOutCubic);
        if (ring > 0 && ring < 1) {
          canvas.drawCircle(
            _tri,
            ring * 120,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5 * (1 - ring) + 0.4
              ..color = AppColors.primaryText.withValues(
                alpha: 0.5 * (1 - ring),
              )
              ..blendMode = BlendMode.plus,
          );
        }
      }
      canvas.save();
      canvas.translate(_tri.dx, _tri.dy);
      canvas.rotate((1 - pop) * -0.6);
      canvas.scale(pop);
      canvas.translate(-_tri.dx, -_tri.dy);
      canvas.drawPath(
        _triPath,
        Paint()
          ..color = _c(AppColors.primaryText, o)
          ..blendMode = bm,
      );
      canvas.restore();
    }

    final g = _seg(tt, 0.64, 0.82, Curves.easeInOut);
    if (main && g > 0 && g < 1) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..addRect(_leftBar)
          ..addRect(_rightBar)
          ..addPath(_diag, Offset.zero),
      );
      canvas.translate(-50 + g * 320, _h / 2);
      canvas.rotate(-0.42);
      canvas.drawRect(
        const Rect.fromLTRB(-24, -300, 24, 300),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(
            const Offset(-24, 0),
            const Offset(24, 0),
            const [Color(0x00FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)],
            const [0.0, 0.5, 1.0],
          ),
      );
      canvas.restore();
    }

    canvas.restore();
  }

  void _drawStreaks(Canvas canvas, Size size, double v) {
    final c = size.center(Offset.zero);
    for (final s in _streaks) {
      final p = _seg(v, 0.78 + s.delay, 0.98, Curves.easeOut);
      final bump = math.sin(p * math.pi);
      if (bump < 0.02) continue;
      final h = size.height * (0.45 + s.len * 0.9);
      final x = c.dx + s.x * size.width * 0.55 * (1 + p * 0.6);
      final rect = Rect.fromLTWH(x - s.w / 2, c.dy - h / 2, s.w, h);
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            [
              s.color.withValues(alpha: 0),
              s.color.withValues(alpha: 0.7 * bump),
              s.color.withValues(alpha: 0),
            ],
            const [0.0, 0.5, 1.0],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NetfluxPainter old) => old.t != t;
}
