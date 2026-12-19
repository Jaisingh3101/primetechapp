import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_pages.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Logo animations
  late AnimationController _logoController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<Offset> _logoSlide;

  // Background shimmer / particles
  late AnimationController _bgController;
  late Animation<double> _bgRotate;

  // Tagline text animation
  late AnimationController _textController;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  // Shimmer line animation
  late AnimationController _shimmerController;
  late Animation<double> _shimmerPos;

  // Bottom bar reveal
  late AnimationController _barController;
  late Animation<double> _barWidth;

  @override
  void initState() {
    super.initState();

    // --- Background slow spin ---
    _bgController = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat();
    _bgRotate = Tween<double>(begin: 0, end: 1).animate(_bgController);

    // --- Logo: fade + scale + slide up ---
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );

    // --- Shimmer sweep ---
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _shimmerPos = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );


    _textController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    // --- Bottom bar ---
    _barController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _barWidth = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _barController, curve: Curves.easeOut),
    );

    // --- Sequence ---
    _logoController.forward().then((_) {
      _shimmerController.forward().then((_) {
        _textController.forward();
        _barController.forward();
      });
    });

    Future.delayed(const Duration(seconds: 3), () async {
      const storage = FlutterSecureStorage();
      String? token = await storage.read(key: 'token');
      if (token != null && token.isNotEmpty) {
        Get.offAllNamed(Routes.dashboard);
      } else {
        Get.offAllNamed(Routes.login);
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _bgController.dispose();
    _textController.dispose();
    _shimmerController.dispose();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── 1. Animated background gradient orbs ──────────────────────
          AnimatedBuilder(
            animation: _bgRotate,
            builder: (_, __) {
              final angle = _bgRotate.value * 2 * 3.14159;
              return Stack(
                children: [
                  // Top-left orb - Changed to Primary Color (Dark Red)
                  Positioned(
                    top: -80,
                    left: -80 + 40 * (0.5 - 0.5 * _bgRotate.value.abs()),
                    child: _GlowOrb(
                      color: AppColors.primaryLight.withValues(alpha: 0.15),
                      size: size.width * 0.75,
                    ),
                  ),
                  // Bottom-right orb - Changed to Secondary Color (Grey)
                  Positioned(
                    bottom: -100 + 30 * _bgRotate.value,
                    right: -60,
                    child: _GlowOrb(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      size: size.width * 0.8,
                    ),
                  ),
                  // Center rotating ring
                  Center(
                    child: Transform.rotate(
                      angle: angle,
                      child: Container(
                        width: size.width * 1.1,
                        height: size.width * 1.1,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.02),
                            width: 60,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Inner rotating ring
                  Center(
                    child: Transform.rotate(
                      angle: -angle * 1.5,
                      child: Container(
                        width: size.width * 0.7,
                        height: size.width * 0.7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.04),
                            width: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // ── 2. Dot grid overlay ───────────────────────────────────────
          Opacity(
            opacity: 0.1,
            child: CustomPaint(
              size: size,
              painter: _DotGridPainter(),
            ),
          ),

          // ── 3. Main content ───────────────────────────────────────────
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo card with glass morphism
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (_, __) {
                    return FadeTransition(
                      opacity: _logoFade,
                      child: SlideTransition(
                        position: _logoSlide,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: _LogoCard(
                            shimmerPos: _shimmerPos,
                            shimmerController: _shimmerController,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 36),

                // Tagline
                AnimatedBuilder(
                  animation: _textController,
                  builder: (_, __) {
                    return FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            Text(
                              'Prime Tech Services',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                                letterSpacing: 1.2,
                                shadows: [
                                  Shadow(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Animated bar
                            AnimatedBuilder(
                              animation: _barController,
                              builder: (_, __) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: SizedBox(
                                    height: 3,
                                    width: 180 * _barWidth.value,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            AppColors.primary,
                                            AppColors.primaryLight,
                                            AppColors.primary,
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'PROPERTY EVALUATION',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondary,
                                letterSpacing: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // ── 4. Bottom pulsing dots ─────────────────────────────────────
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _barController,
              builder: (_, __) {
                return FadeTransition(
                  opacity: _barWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      return _PulsingDot(delay: Duration(milliseconds: i * 200));
                    }),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}

// ─── Logo Card with shimmer ───────────────────────────────────────────────────
class _LogoCard extends StatelessWidget {
  final Animation<double> shimmerPos;
  final AnimationController shimmerController;

  const _LogoCard({
    required this.shimmerPos,
    required this.shimmerController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        color: AppColors.white,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 40,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 20,
            spreadRadius: -5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Stack(
          children: [
            // Logo image
            Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Image.asset(
                  'assets/images/splash.png', // Corrected path to logo.png
                  fit: BoxFit.contain,
                ),
              ),
            ),
            // Shimmer sweep
            AnimatedBuilder(
              animation: shimmerController,
              builder: (_, __) {
                return Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(200 * shimmerPos.value, 0),
                    child: Transform(
                      transform: Matrix4.skewX(-0.4),
                      child: Container(
                        width: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppColors.white.withValues(alpha: 0.6), // Bright white shimmer
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Glow Orb ─────────────────────────────────────────────────────────────────
class _GlowOrb extends StatelessWidget {
  final Color color;
  final double size;

  const _GlowOrb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}

// ─── Dot Grid Painter ─────────────────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.3)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;

    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Pulsing Dot ─────────────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  final Duration delay;
  const _PulsingDot({required this.delay});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _a = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeInOut),
    );
    Future.delayed(widget.delay, () {
      if (mounted) _c.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(
              AppColors.primaryLight,
              AppColors.primary,
              _a.value,
            )!.withValues(alpha: _a.value),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: _a.value * 0.4),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}