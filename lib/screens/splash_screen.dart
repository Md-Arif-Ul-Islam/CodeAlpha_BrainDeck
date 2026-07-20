import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../screens/main_navigation_holder.dart';

/// Splash screen shown on app launch.
///
/// Features:
///   - Animated sea-wave background (3 layered sine waves).
///   - Floating app icon that scales in.
///   - App name + tagline that fade and slide up.
///   - Automatically navigates to [MainNavigationHolder] after the animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Wave animation — loops continuously
  late final AnimationController _waveController;

  // Content (icon + text) entrance animation — plays once
  late final AnimationController _contentController;

  late final Animation<double> _iconScale;
  late final Animation<double> _iconOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textOpacity;
  late final Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();

    // Continuous wave oscillation
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // One-shot content entrance (1.4 s)
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Icon: scales from 0.4 → 1.0 and fades in
    _iconScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );
    _iconOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // App name slides up from 30 px below + fades
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.6),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
      ),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.4, 0.75, curve: Curves.easeIn),
      ),
    );

    // Tagline fades in last
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.65, 1.0, curve: Curves.easeIn),
      ),
    );

    // Start the entrance after a brief pause
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _contentController.forward();
    });

    // Navigate away after 3.2 seconds
    Future.delayed(const Duration(milliseconds: 3200), _navigate);
  }

  void _navigate() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => const MainNavigationHolder(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeIn,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient sky background ─────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A1040), // deep night sky
                  Color(0xFF3B2D8F), // mid-purple
                  Color(0xFF6C63FF), // vibrant indigo horizon
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // ── Animated sea waves (bottom half of screen) ─────────────
          AnimatedBuilder(
            animation: _waveController,
            builder: (_, __) {
              return CustomPaint(
                size: size,
                painter: _WavePainter(
                  animationValue: _waveController.value,
                ),
              );
            },
          ),

          // ── Floating particles / stars ──────────────────────────────
          ...List.generate(12, (i) => _Star(index: i, screenSize: size)),

          // ── Central content ─────────────────────────────────────────
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // App icon with scale + opacity entrance
                AnimatedBuilder(
                  animation: _contentController,
                  builder: (_, __) => Opacity(
                    opacity: _iconOpacity.value,
                    child: Transform.scale(
                      scale: _iconScale.value,
                      child: _AppIcon(),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // App name slides up
                AnimatedBuilder(
                  animation: _contentController,
                  builder: (_, __) => FadeTransition(
                    opacity: _textOpacity,
                    child: SlideTransition(
                      position: _textSlide,
                      child: const Text(
                        'BrainDeck',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 2.0,
                          shadows: [
                            Shadow(
                              color: Color(0xFF6C63FF),
                              blurRadius: 24,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Tagline fades in after name
                AnimatedBuilder(
                  animation: _contentController,
                  builder: (_, __) => Opacity(
                    opacity: _taglineOpacity.value,
                    child: const Text(
                      'Study Smarter. Learn Deeper.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Loading dots at bottom ──────────────────────────────────
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _contentController,
              builder: (_, __) => Opacity(
                opacity: _taglineOpacity.value,
                child: const _LoadingDots(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Wave Painter — draws 3 layered sine waves
// ---------------------------------------------------------------------------

class _WavePainter extends CustomPainter {
  final double animationValue; // 0.0 → 1.0 looping

  const _WavePainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    _drawWave(
      canvas: canvas,
      size: size,
      yFactor: 0.62,      // vertical position (fraction of height)
      amplitude: 22,
      frequency: 1.4,
      phaseShift: animationValue * 2 * math.pi,
      color: const Color(0xFF4A47A3).withValues(alpha: 0.55),
    );
    _drawWave(
      canvas: canvas,
      size: size,
      yFactor: 0.67,
      amplitude: 18,
      frequency: 1.8,
      phaseShift: animationValue * 2 * math.pi + math.pi * 0.6,
      color: const Color(0xFF6C63FF).withValues(alpha: 0.45),
    );
    _drawWave(
      canvas: canvas,
      size: size,
      yFactor: 0.72,
      amplitude: 14,
      frequency: 2.2,
      phaseShift: animationValue * 2 * math.pi + math.pi * 1.2,
      color: const Color(0xFF9D97FF).withValues(alpha: 0.35),
    );
    // Solid deep-sea base below the waves
    final basePaint = Paint()
      ..color = const Color(0xFF2D2870).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
      basePaint,
    );
  }

  void _drawWave({
    required Canvas canvas,
    required Size size,
    required double yFactor,
    required double amplitude,
    required double frequency,
    required double phaseShift,
    required Color color,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final baseY = size.height * yFactor;

    path.moveTo(0, baseY);

    for (double x = 0; x <= size.width; x += 1) {
      final normalizedX = x / size.width;
      final y = baseY +
          amplitude *
              math.sin(normalizedX * 2 * math.pi * frequency + phaseShift);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.animationValue != animationValue;
}

// ---------------------------------------------------------------------------
// App Icon widget
// ---------------------------------------------------------------------------

class _AppIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.6),
            blurRadius: 40,
            spreadRadius: 4,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Image.asset(
          'assets/icons/app_icon.jpg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Floating star particles
// ---------------------------------------------------------------------------

class _Star extends StatefulWidget {
  final int index;
  final Size screenSize;

  const _Star({required this.index, required this.screenSize});

  @override
  State<_Star> createState() => _StarState();
}

class _StarState extends State<_Star> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final double _x;
  late final double _y;
  late final double _size;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(widget.index * 137 + 42);
    _x = rng.nextDouble();
    _y = rng.nextDouble() * 0.55; // only upper portion (sky)
    _size = rng.nextDouble() * 3 + 1;

    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800 + rng.nextInt(1200)),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _x * widget.screenSize.width,
      top: _y * widget.screenSize.height,
      child: FadeTransition(
        opacity: _ctrl,
        child: Container(
          width: _size,
          height: _size,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading dots at the bottom
// ---------------------------------------------------------------------------

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            // Each dot pulses with a phase offset
            final phase = i / 3.0;
            final t = (_ctrl.value + phase) % 1.0;
            final scale = 0.6 + 0.4 * math.sin(t * math.pi);
            final opacity = 0.4 + 0.6 * math.sin(t * math.pi);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
