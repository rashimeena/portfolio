import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// High-performance interactive background for the hero section.
///
/// Renders dense, continuous horizontal streams of binary digits and
/// Flutter/Dart snippets on a [CustomPaint] inside a [RepaintBoundary], driven
/// by a [Ticker] and [ChangeNotifier] simulation with zero widget rebuilds.
class AnimatedBackground extends StatefulWidget {
  /// Optional external cursor position notifier in local coordinates.
  /// When provided by a parent (e.g. `HomeSection`), the background continues
  /// tracking smoothly even while hovering over interactive foreground widgets.
  final ValueListenable<Offset?>? cursorNotifier;

  const AnimatedBackground({
    super.key,
    this.cursorNotifier,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final _BackgroundSimulation _simulation;
  late final ValueNotifier<Offset?> _fallbackCursorNotifier;

  Duration _lastElapsed = Duration.zero;
  bool _animationsDisabled = false;
  Color? _lastPrimary;
  Color? _lastSecondary;

  ValueListenable<Offset?> get _activeCursorNotifier =>
      widget.cursorNotifier ?? _fallbackCursorNotifier;

  @override
  void initState() {
    super.initState();
    _fallbackCursorNotifier = ValueNotifier<Offset?>(null);
    _simulation = _BackgroundSimulation();
    _ticker = createTicker(_onTick);
    _activeCursorNotifier.addListener(_onCursorChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final colorScheme = Theme.of(context).colorScheme;
    if (_lastPrimary != colorScheme.primary ||
        _lastSecondary != colorScheme.secondary) {
      _lastPrimary = colorScheme.primary;
      _lastSecondary = colorScheme.secondary;
      _simulation.configurePalette(
        primary: colorScheme.primary,
        secondary: colorScheme.secondary,
      );
    }

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations != _animationsDisabled) {
      _animationsDisabled = disableAnimations;
      _syncTicker();
    } else if (!_animationsDisabled && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cursorNotifier != widget.cursorNotifier) {
      (oldWidget.cursorNotifier ?? _fallbackCursorNotifier)
          .removeListener(_onCursorChanged);
      _activeCursorNotifier.addListener(_onCursorChanged);
      _onCursorChanged();
    }
  }

  void _syncTicker() {
    if (_animationsDisabled) {
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _onCursorChanged() {
    _simulation.setCursorTarget(_activeCursorNotifier.value);
    if (_animationsDisabled) {
      _simulation.snapCursorForReducedMotion();
    }
  }

  void _onTick(Duration elapsed) {
    final dtRaw = _lastElapsed == Duration.zero
        ? 1 / 60
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;

    // Clamp delta to avoid huge jumps after backgrounding/tab switches.
    final dt = dtRaw.clamp(0.0, 0.05);
    _simulation.step(dt);
  }

  @override
  void dispose() {
    _activeCursorNotifier.removeListener(_onCursorChanged);
    _ticker.dispose();
    _fallbackCursorNotifier.dispose();
    _simulation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    Widget content = RepaintBoundary(
      child: ColoredBox(
        color: scaffoldBg,
        child: CustomPaint(
          painter: _AnimatedBackgroundPainter(
            simulation: _simulation,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );

    if (widget.cursorNotifier == null) {
      content = MouseRegion(
        onHover: (event) => _fallbackCursorNotifier.value = event.localPosition,
        onExit: (_) => _fallbackCursorNotifier.value = null,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerMove: (event) =>
              _fallbackCursorNotifier.value = event.localPosition,
          child: content,
        ),
      );
    }

    return IgnorePointer(
      ignoring: widget.cursorNotifier != null,
      child: content,
    );
  }
}

/// Individual token queued inside a continuous horizontal stream lane.
class _StreamToken {
  _StreamToken({
    required this.laneIndex,
    required this.yRatio,
    required this.speed,
    required this.depthBucket,
    required this.isSecondary,
    required this.text,
  });

  final int laneIndex;
  final double yRatio;
  final double speed;
  final int depthBucket;
  final bool isSecondary;
  final String text;

  double x = 0;

  // Local spring-damper distortion near the cursor.
  double offsetX = 0;
  double offsetY = 0;
  double velX = 0;
  double velY = 0;

  TextPainter? painter;

  double get width => painter?.width ?? 0;
  double get height => painter?.height ?? 0;
}

class _BackgroundSimulation extends ChangeNotifier {
  static const List<String> _binaryTokens = [
    '01001101',
    '10110010',
    '01101100',
    '11010010',
    '00110101',
    '10011101',
    '01110010',
    '11001010',
    '01010110',
    '10101100',
    '00101110',
    '11100010',
  ];

  static const List<String> _flutterTokens = [
    'Widget',
    'build(context)',
    'const SizedBox()',
    'StatefulWidget',
    'CustomPainter',
    'RepaintBoundary',
    'BLoC',
    'EdgeInsets.all()',
    'BoxDecoration',
    'Theme.of(context)',
    'Curves.easeOut',
    'Future<void>',
    'ValueNotifier',
    'final',
    'async',
    'Canvas',
  ];

  static const int _laneCount = 26;
  static const int _tokensPerLane = 22;
  static const double _tokenGap = 18.0;

  final List<_StreamToken> tokens = _createTokens();
  final Map<String, TextPainter> _painterCache = {};

  Color primary = const Color(0xFF00E5FF);
  Color secondary = const Color(0xFF64FFDA);

  Size canvasSize = Size.zero;
  bool _positionsInitialized = false;

  Offset? _cursorTarget;
  Offset? _prevCursorTarget;
  double _cursorVelX = 0;
  double _cursorVelY = 0;

  Offset? glowPosition;
  double glowAlpha = 0.0;

  static List<_StreamToken> _createTokens() {
    final rng = math.Random(42);
    final list = <_StreamToken>[];

    for (var lane = 0; lane < _laneCount; lane++) {
      final yRatio = (lane + 0.45) / _laneCount;
      final depthBucket = lane % 4;
      final depth = 0.25 + depthBucket * 0.24;
      final speed = 30.0 + depth * 42.0;
      final isSecondary = lane % 3 == 0;

      for (var slot = 0; slot < _tokensPerLane; slot++) {
        final useFlutter = (lane + slot).isOdd;
        final text = useFlutter
            ? _flutterTokens[rng.nextInt(_flutterTokens.length)]
            : _binaryTokens[rng.nextInt(_binaryTokens.length)];

        list.add(
          _StreamToken(
            laneIndex: lane,
            yRatio: yRatio,
            speed: speed,
            depthBucket: depthBucket,
            isSecondary: isSecondary,
            text: text,
          ),
        );
      }
    }
    return list;
  }

  TextPainter _getCachedPainter({
    required String text,
    required int depthBucket,
    required bool isSecondary,
  }) {
    final key = '$text|$depthBucket|$isSecondary';
    final existing = _painterCache[key];
    if (existing != null) return existing;

    final depth = 0.25 + depthBucket * 0.24;
    final fontSize = 11.0 + depth * 2.6;
    final alpha = (0.09 + depth * 0.13).clamp(0.09, 0.22);
    final accent = isSecondary ? secondary : primary;

    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontFamilyFallback: const ['Consolas', 'Courier New', 'monospace'],
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.9,
          color: accent.withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    );
    painter.layout();
    _painterCache[key] = painter;
    return painter;
  }

  void configurePalette({
    required Color primary,
    required Color secondary,
  }) {
    this.primary = primary;
    this.secondary = secondary;
    _painterCache.clear();

    for (final token in tokens) {
      token.painter = _getCachedPainter(
        text: token.text,
        depthBucket: token.depthBucket,
        isSecondary: token.isSecondary,
      );
    }

    _positionsInitialized = false;
    _layoutInitialStreams();
    notifyListeners();
  }

  void updateCanvasSize(Size size) {
    if (size == Size.zero) return;
    canvasSize = size;
    if (!_positionsInitialized) {
      _layoutInitialStreams();
    }
  }

  void _layoutInitialStreams() {
    if (canvasSize == Size.zero) return;

    // Stagger each lane's start so tokens are dense across the full viewport.
    final laneCursors = List<double>.generate(
      _laneCount,
      (lane) => -60.0 - (lane % 5) * 32.0,
    );

    for (final token in tokens) {
      final lane = token.laneIndex;
      token.x = laneCursors[lane];
      laneCursors[lane] += token.width + _tokenGap;
    }
    _positionsInitialized = true;
  }

  void setCursorTarget(Offset? target) {
    _cursorTarget = target;
    if (target == null) {
      _prevCursorTarget = null;
    }
  }

  void snapCursorForReducedMotion() {
    if (_cursorTarget != null) {
      glowPosition = _cursorTarget;
      glowAlpha = 1.0;
    } else {
      glowAlpha = 0.0;
    }
    notifyListeners();
  }

  void step(double dt) {
    final width = canvasSize.width;
    final height = canvasSize.height;

    // 1. Track cursor glow smoothly and tightly without lag.
    final target = _cursorTarget;
    if (target != null) {
      if (_prevCursorTarget != null && dt > 0.0001) {
        final instVx =
            ((target.dx - _prevCursorTarget!.dx) / dt).clamp(-1800.0, 1800.0);
        final instVy =
            ((target.dy - _prevCursorTarget!.dy) / dt).clamp(-1800.0, 1800.0);
        final velBlend = 1.0 - math.exp(-18.0 * dt);
        _cursorVelX = ui.lerpDouble(_cursorVelX, instVx, velBlend) ?? 0.0;
        _cursorVelY = ui.lerpDouble(_cursorVelY, instVy, velBlend) ?? 0.0;
      }
      _prevCursorTarget = target;

      if (glowPosition == null) {
        glowPosition = target;
      } else {
        final glowFactor = 1.0 - math.exp(-38.0 * dt);
        glowPosition = Offset.lerp(glowPosition, target, glowFactor);
      }
      final alphaFactor = 1.0 - math.exp(-18.0 * dt);
      glowAlpha = ui.lerpDouble(glowAlpha, 1.0, alphaFactor) ?? 1.0;
    } else {
      final decay = math.exp(-10.0 * dt);
      _cursorVelX *= decay;
      _cursorVelY *= decay;

      final alphaFactor = 1.0 - math.exp(-10.0 * dt);
      glowAlpha = ui.lerpDouble(glowAlpha, 0.0, alphaFactor) ?? 0.0;
      if (glowAlpha < 0.01) {
        glowAlpha = 0.0;
      }
    }

    // 2. Advance continuous horizontal streams and apply local cursor distortion.
    if (width > 0 && height > 0) {
      if (!_positionsInitialized) {
        _layoutInitialStreams();
      }

      final laneMinX = List<double>.filled(_laneCount, double.infinity);
      for (final token in tokens) {
        token.x += token.speed * dt;
        if (token.x < laneMinX[token.laneIndex]) {
          laneMinX[token.laneIndex] = token.x;
        }
      }

      for (final token in tokens) {
        if (token.x > width + 40.0) {
          final lane = token.laneIndex;
          final newX = math.min(
            -token.width - _tokenGap,
            laneMinX[lane] - token.width - _tokenGap,
          );
          token.x = newX;
          laneMinX[lane] = newX;
        }
      }

      const distortRadius = 155.0;
      const distortRadiusSq = distortRadius * distortRadius;
      const springK = 55.0;
      const damping = 10.5;

      for (final token in tokens) {
        final centerX = token.x + token.width * 0.5;
        final centerY = token.yRatio * height + token.height * 0.5;

        var forceX = -springK * token.offsetX - damping * token.velX;
        var forceY = -springK * token.offsetY - damping * token.velY;

        if (target != null) {
          final dx = centerX + token.offsetX - target.dx;
          final dy = centerY + token.offsetY - target.dy;
          final distSq = dx * dx + dy * dy;

          if (distSq < distortRadiusSq) {
            final dist = math.sqrt(distSq);
            final falloff = 1.0 - (dist / distortRadius);
            final smoothFalloff = falloff * falloff;

            if (dist > 0.001) {
              const repelStrength = 1750.0;
              forceX += (dx / dist) * smoothFalloff * repelStrength * 0.75;
              forceY += (dy / dist) * smoothFalloff * repelStrength * 1.15;
            } else {
              forceY += smoothFalloff * 900.0;
            }

            // Directional wake distortion from cursor movement (up/down/sideways).
            forceX += _cursorVelX * smoothFalloff * 0.45;
            forceY += _cursorVelY * smoothFalloff * 0.55;
          }
        }

        token.velX += forceX * dt;
        token.velY += forceY * dt;
        token.offsetX = (token.offsetX + token.velX * dt).clamp(-65.0, 65.0);
        token.offsetY = (token.offsetY + token.velY * dt).clamp(-65.0, 65.0);
      }
    }

    notifyListeners();
  }
}

class _AnimatedBackgroundPainter extends CustomPainter {
  _AnimatedBackgroundPainter({
    required this.simulation,
  }) : super(repaint: simulation);

  final _BackgroundSimulation simulation;
  final Paint _glowPaint = Paint();

  static const double _glowRadius = 115.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    simulation.updateCanvasSize(size);

    // 1. Draw compact cursor radial glow directly on canvas.
    final glowPos = simulation.glowPosition;
    final glowAlpha = simulation.glowAlpha;
    if (glowPos != null && glowAlpha > 0.01) {
      _glowPaint.shader = ui.Gradient.radial(
        glowPos,
        _glowRadius,
        [
          simulation.primary.withValues(alpha: 0.18 * glowAlpha),
          simulation.primary.withValues(alpha: 0.06 * glowAlpha),
          simulation.primary.withValues(alpha: 0.0),
        ],
        const [0.0, 0.5, 1.0],
      );
      canvas.drawCircle(glowPos, _glowRadius, _glowPaint);
    }

    // 2. Draw dense continuous horizontal binary & Flutter code tokens.
    for (final token in simulation.tokens) {
      final painter = token.painter;
      if (painter == null) continue;

      final drawX = token.x + token.offsetX;
      final drawY = token.yRatio * size.height + token.offsetY;

      if (drawX + token.width < -50 || drawX > size.width + 50) {
        continue;
      }

      painter.paint(canvas, Offset(drawX, drawY));
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedBackgroundPainter oldDelegate) =>
      oldDelegate.simulation != simulation;
}
