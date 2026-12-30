import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  final GameController controller;
  const SplashScreen({super.key, required this.controller});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introCtrl;
  late final AnimationController _glowCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _navTimer;
  double _progress = 0.0;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _scaleAnim = CurvedAnimation(parent: _introCtrl, curve: Curves.elasticOut);
    _fadeAnim = CurvedAnimation(parent: _introCtrl, curve: Curves.easeIn);

    _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (t) {
      if (!mounted) return;
      setState(() {
        _progress = (_progress + 0.025).clamp(0.0, 1.0);
      });
    });

    _navTimer = Timer(const Duration(milliseconds: 2200), _goHome);
  }

  void _goHome() {
    if (!mounted) return;
    _progressTimer?.cancel();
    _navTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => MainShell(controller: widget.controller),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _navTimer?.cancel();
    _introCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    final mascotSize = (screenH * 0.28).clamp(130.0, 230.0);

    return Scaffold(
      body: GestureDetector(
        onTap: _goHome,
        child: NomzoBackdrop(
          animate: true,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: NomzoColors.bgCardLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: NomzoColors.yellow.withValues(alpha: 0.7),
                      ),
                    ),
                    child: const Text(
                      'OFFLINE TESTING BUILD • v1.0',
                      style: TextStyle(
                        color: NomzoColors.yellow,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _glowCtrl,
                          builder: (_, _) {
                            final r = mascotSize * (0.95 + 0.12 * _glowCtrl.value);
                            return Container(
                              width: r,
                              height: r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    NomzoColors.orange.withValues(alpha: 0.45),
                                    NomzoColors.yellow.withValues(alpha: 0.16),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        MascotImage(size: mascotSize, animate: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              NomzoColors.yellowLight,
                              NomzoColors.yellow,
                              NomzoColors.orange,
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            GameData.brandName,
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              color: Colors.white,
                              height: 1.0,
                              shadows: [
                                Shadow(
                                  color: Color(0xFF3E0F6E),
                                  offset: Offset(0, 5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          GameData.brandSubtitle,
                          style: TextStyle(
                            color: NomzoColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 240,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 10,
                            backgroundColor: NomzoColors.bgDeep,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              NomzoColors.yellow,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Loading tasty adventure...',
                          style: TextStyle(
                            color: NomzoColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    GameData.developerCredit,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: NomzoColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
