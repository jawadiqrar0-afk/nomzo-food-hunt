import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';
import 'food_battle_screen.dart';
import 'treasure_hunt_screen.dart';

class MapScreen extends StatefulWidget {
  final GameController controller;
  const MapScreen({super.key, required this.controller});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _openZoneSheet(GameZone zone) {
    final c = widget.controller;
    final unlocked = c.isZoneUnlocked(zone);
    final stars = c.getZoneStars(zone.id);
    SoundService.instance.play(SfxType.tap);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: NomzoColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: NomzoColors.yellow, width: 1.8),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: NomzoColors.borderPurple,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Color(zone.accentColorHex).withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Color(zone.accentColorHex),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        unlocked ? zone.emoji : '🔒',
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zone.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          zone.subtitle,
                          style: const TextStyle(
                            color: NomzoColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            for (int i = 0; i < 3; i++)
                              Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: i < stars
                                    ? NomzoColors.yellow
                                    : NomzoColors.borderPurple,
                              ),
                            const SizedBox(width: 8),
                            Text(
                              '${zone.foods.length} Foods • ${zone.rows}x${zone.cols}',
                              style: const TextStyle(
                                color: NomzoColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: NomzoColors.bgDeep,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      '🪙 +${zone.rewardCoins}',
                      style: const TextStyle(
                        color: NomzoColors.yellow,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '💎 +${zone.rewardDiamonds}',
                      style: const TextStyle(
                        color: NomzoColors.cyan,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '⚡ +${zone.rewardXp} XP',
                      style: const TextStyle(
                        color: NomzoColors.emerald,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (unlocked) ...[
                NomzoButton(
                  label: 'START TREASURE HUNT',
                  emoji: '🧭',
                  style: NomzoButtonStyle.orange,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TreasureHuntScreen(
                          controller: c,
                          zone: zone,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                NomzoButton(
                  label: 'CHALLENGE ${zone.boss.name.toUpperCase()}',
                  emoji: zone.boss.emoji,
                  style: NomzoButtonStyle.purple,
                  height: 44,
                  fontSize: 13,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          body: NomzoBackdrop(
                            animate: c.state.animationsEnabled,
                            child: FoodBattleScreen(
                              controller: c,
                              initialBossZone: zone,
                              showBackButton: true,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: NomzoColors.bgDeep,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: NomzoColors.orange),
                  ),
                  child: Text(
                    'Reach Level ${zone.requiredLevel} to unlock this island!\nCurrent XP: ${c.state.xp} (Need ${(zone.requiredLevel - 1) * PlayerState.xpPerLevel} XP)',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: NomzoColors.yellow,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                NomzoButton(
                  label: 'OK, GOT IT',
                  style: NomzoButtonStyle.purple,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final zones = GameData.zones;
    final totalStars = zones.fold<int>(0, (sum, z) => sum + c.getZoneStars(z.id));

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          TopCurrencyBar(controller: c),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🗺️ TREASURE MAP',
                        style: TextStyle(
                          color: NomzoColors.yellow,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Tap any glowing island to hunt or battle!',
                        style: TextStyle(
                          color: NomzoColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: NomzoColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: NomzoColors.yellow, width: 1.4),
                  ),
                  child: Text(
                    '⭐ $totalStars/${zones.length * 3}',
                    style: const TextStyle(
                      color: NomzoColors.yellow,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: NomzoColors.borderPurple, width: 2),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF3E1C7A),
                      Color(0xFF281054),
                      Color(0xFF1A093A),
                    ],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final mapW = constraints.maxWidth;
                      final mapH = max(560.0, constraints.maxHeight);
                      return SingleChildScrollView(
                        reverse: true,
                        child: SizedBox(
                          width: mapW,
                          height: mapH,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _TreasureMapPainter(zones: zones),
                                ),
                              ),
                              // Decorative Compass Rose
                              const Positioned(
                                right: 14,
                                top: 14,
                                child: _CompassBadge(),
                              ),
                              // Island Nodes
                              for (final zone in zones)
                                _MapNodeWidget(
                                  zone: zone,
                                  mapWidth: mapW,
                                  mapHeight: mapH,
                                  unlocked: c.isZoneUnlocked(zone),
                                  stars: c.getZoneStars(zone.id),
                                  pulseAnim: _pulseCtrl,
                                  onTap: () => _openZoneSheet(zone),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassBadge extends StatelessWidget {
  const _CompassBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: NomzoColors.bgDeep.withValues(alpha: 0.78),
        border: Border.all(color: NomzoColors.yellow, width: 1.5),
      ),
      child: const Center(
        child: Text('🧭', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}

class _MapNodeWidget extends StatelessWidget {
  final GameZone zone;
  final double mapWidth;
  final double mapHeight;
  final bool unlocked;
  final int stars;
  final Animation<double> pulseAnim;
  final VoidCallback onTap;

  const _MapNodeWidget({
    required this.zone,
    required this.mapWidth,
    required this.mapHeight,
    required this.unlocked,
    required this.stars,
    required this.pulseAnim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Color(zone.accentColorHex);
    const nodeW = 104.0;
    final left = (zone.mapX * mapWidth - nodeW / 2).clamp(8.0, mapWidth - nodeW - 8.0);
    final top = (zone.mapY * mapHeight - 36).clamp(12.0, mapHeight - 102.0);

    return Positioned(
      left: left,
      top: top,
      width: nodeW,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: pulseAnim,
              builder: (_, child) {
                final scale = unlocked ? (1.0 + 0.06 * pulseAnim.value) : 1.0;
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: unlocked
                        ? [accent, accent.withValues(alpha: 0.55)]
                        : [const Color(0xFF4B386B), const Color(0xFF2B1F42)],
                  ),
                  border: Border.all(
                    color: unlocked ? NomzoColors.yellow : NomzoColors.borderPurple,
                    width: 3,
                  ),
                  boxShadow: [
                    if (unlocked)
                      BoxShadow(
                        color: accent.withValues(alpha: 0.55),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Center(
                  child: Text(
                    unlocked ? zone.emoji : '🔒',
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: NomzoColors.bgDeep.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: unlocked ? accent : NomzoColors.borderPurple,
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    zone.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (unlocked)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < 3; i++)
                          Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: i < stars
                                ? NomzoColors.yellow
                                : NomzoColors.borderPurple,
                          ),
                      ],
                    )
                  else
                    Text(
                      'LVL ${zone.requiredLevel}',
                      style: const TextStyle(
                        color: NomzoColors.orangeLight,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TreasureMapPainter extends CustomPainter {
  final List<GameZone> zones;
  _TreasureMapPainter({required this.zones});

  @override
  void paint(Canvas canvas, Size size) {
    // Decorative wave lines & islands halo
    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (double y = 40; y < size.height; y += 56) {
      final path = Path()..moveTo(0, y);
      for (double x = 0; x <= size.width; x += 28) {
        path.lineTo(x, y + sin(x * 0.04 + y) * 5);
      }
      canvas.drawPath(path, wavePaint);
    }

    // Soft island bases behind nodes
    for (final z in zones) {
      final center = Offset(z.mapX * size.width, z.mapY * size.height);
      final haloPaint = Paint()
        ..color = Color(z.accentColorHex).withValues(alpha: 0.14);
      canvas.drawOval(
        Rect.fromCenter(center: center + const Offset(0, 10), width: 132, height: 64),
        haloPaint,
      );
    }

    // Winding dashed golden trail connecting zones
    final trailPath = Path();
    for (int i = 0; i < zones.length; i++) {
      final pt = Offset(zones[i].mapX * size.width, zones[i].mapY * size.height);
      if (i == 0) {
        trailPath.moveTo(pt.dx, pt.dy);
      } else {
        final prev = Offset(
          zones[i - 1].mapX * size.width,
          zones[i - 1].mapY * size.height,
        );
        final ctrl = Offset((prev.dx + pt.dx) / 2, (prev.dy + pt.dy) / 2 - 22);
        trailPath.quadraticBezierTo(ctrl.dx, ctrl.dy, pt.dx, pt.dy);
      }
    }

    final dashPaint = Paint()
      ..color = NomzoColors.yellow.withValues(alpha: 0.72)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final metric in trailPath.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final next = min(d + 10, metric.length);
        canvas.drawPath(metric.extractPath(d, next), dashPaint);
        d += 20;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TreasureMapPainter oldDelegate) => false;
}
