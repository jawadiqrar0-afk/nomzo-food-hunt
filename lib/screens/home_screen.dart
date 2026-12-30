import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';
import 'achievements_screen.dart';
import 'help_support_screen.dart';
import 'leaderboard_screen.dart';
import 'missions_screen.dart';
import 'settings_screen.dart';
import 'treasure_hunt_screen.dart';

class HomeScreen extends StatelessWidget {
  final GameController controller;
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  void _openQuickHunt(BuildContext context) {
    final unlocked = GameData.zones.where(controller.isZoneUnlocked).toList();
    final targetZone = unlocked.isNotEmpty ? unlocked.last : GameData.zones.first;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TreasureHuntScreen(
          controller: controller,
          zone: targetZone,
        ),
      ),
    );
  }

  Future<void> _claimDaily(BuildContext context) async {
    final bonus = await controller.claimDailyBonus();
    if (bonus == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Daily Gift! +${bonus['coins']} 🪙  +${bonus['diamonds']} 💎  +${bonus['hints']} 💡  +1 🎁',
        ),
      ),
    );
  }

  Future<void> _refillHints(BuildContext context) async {
    final added = await controller.refillFreeHints();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Free Hint Refill! +$added 💡 added to your pack!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final missionReady = controller.claimableMissionCount;
    final achReady = controller.claimableAchievementCount;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          TopCurrencyBar(
            controller: controller,
            onProfileTap: () => onNavigateTab(4),
            onBoxesTap: () => onNavigateTab(3),
            onHintTap: () => _refillHints(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header row with Settings / Help shortcuts
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NOMZO',
                              style: TextStyle(
                                color: NomzoColors.yellow,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                height: 1.0,
                              ),
                            ),
                            Text(
                              'Welcome, ${s.playerName}!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: NomzoColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _IconBadgeButton(
                        icon: Icons.help_outline_rounded,
                        tooltip: 'Help & Support',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                HelpSupportScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _IconBadgeButton(
                        icon: Icons.settings_rounded,
                        tooltip: 'Settings',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                SettingsScreen(controller: controller),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Hero Banner with 3D Burger Mascot & Play CTA
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF4C2291),
                          Color(0xFF2D1259),
                        ],
                      ),
                      border: Border.all(
                        color: NomzoColors.yellow.withValues(alpha: 0.7),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: NomzoColors.orange.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        MascotImage(
                          size: 112,
                          animate: s.animationsEnabled,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: NomzoColors.emerald.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: NomzoColors.emerald,
                                    width: 1,
                                  ),
                                ),
                                child: const Text(
                                  'FREE OFFLINE PLAY',
                                  style: TextStyle(
                                    color: NomzoColors.emerald,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Food Treasure\nHunt Adventure!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // XP Progress bar
                              Row(
                                children: [
                                  Text(
                                    'LVL ${s.level}',
                                    style: const TextStyle(
                                      color: NomzoColors.yellow,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: s.levelProgress,
                                        minHeight: 8,
                                        backgroundColor: NomzoColors.bgDeep,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          NomzoColors.yellow,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${s.xpInCurrentLevel}/100',
                                    style: const TextStyle(
                                      color: NomzoColors.textSecondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              NomzoButton(
                                label: 'PLAY HUNT',
                                emoji: '🧭',
                                height: 42,
                                fontSize: 14,
                                style: NomzoButtonStyle.orange,
                                onPressed: () => _openQuickHunt(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Daily Free Gift Banner (replaces ad rewards!)
                  NomzoCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    color: s.canClaimDailyBonus
                        ? const Color(0xFF3E1C6B)
                        : NomzoColors.bgCard,
                    borderColor: s.canClaimDailyBonus
                        ? NomzoColors.yellow
                        : NomzoColors.borderPurple,
                    child: Row(
                      children: [
                        const Text('🎁', style: TextStyle(fontSize: 30)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.canClaimDailyBonus
                                    ? 'Daily Free Gift Ready!'
                                    : 'Daily Gift Claimed',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                s.canClaimDailyBonus
                                    ? 'Coins, diamonds, hints & a mystery box!'
                                    : 'Day ${s.dailyStreak} streak active. Come back tomorrow!',
                                style: const TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        NomzoButton(
                          label: s.canClaimDailyBonus ? 'CLAIM' : 'DONE',
                          height: 36,
                          fontSize: 12,
                          expand: false,
                          style: s.canClaimDailyBonus
                              ? NomzoButtonStyle.yellow
                              : NomzoButtonStyle.purple,
                          onPressed: s.canClaimDailyBonus
                              ? () => _claimDaily(context)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  const SectionHeader(title: 'Game Modes & Rewards'),
                  const SizedBox(height: 8),

                  // Responsive 2-column grid of game actions
                  LayoutBuilder(
                    builder: (ctx, constraints) {
                      final cardWidth = (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _QuickTile(
                            width: cardWidth,
                            emoji: '🗺️',
                            title: 'Treasure Map',
                            subtitle:
                                '${GameData.zones.where(controller.isZoneUnlocked).length}/${GameData.zones.length} Islands',
                            accent: NomzoColors.orange,
                            onTap: () => onNavigateTab(1),
                          ),
                          _QuickTile(
                            width: cardWidth,
                            emoji: '⚔️',
                            title: 'Food Battles',
                            subtitle: '${s.battlesWon} Wins',
                            accent: NomzoColors.red,
                            onTap: () => onNavigateTab(2),
                          ),
                          _QuickTile(
                            width: cardWidth,
                            emoji: '📋',
                            title: 'Daily Missions',
                            subtitle: missionReady > 0
                                ? '$missionReady Ready!'
                                : 'Earn free coins',
                            accent: NomzoColors.emerald,
                            badge: missionReady,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    MissionsScreen(controller: controller),
                              ),
                            ),
                          ),
                          _QuickTile(
                            width: cardWidth,
                            emoji: '🎁',
                            title: 'Mystery Boxes',
                            subtitle: '${s.mysteryBoxes} Waiting',
                            accent: NomzoColors.yellow,
                            badge: s.mysteryBoxes,
                            onTap: () => onNavigateTab(3),
                          ),
                          _QuickTile(
                            width: cardWidth,
                            emoji: '🏅',
                            title: 'Achievements',
                            subtitle:
                                '${s.claimedAchievements.length}/${GameData.achievements.length} Badges',
                            accent: NomzoColors.pink,
                            badge: achReady,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AchievementsScreen(controller: controller),
                              ),
                            ),
                          ),
                          _QuickTile(
                            width: cardWidth,
                            emoji: '🏆',
                            title: 'Leaderboard',
                            subtitle: 'Offline Demo Ranks',
                            accent: NomzoColors.cyan,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LeaderboardScreen(controller: controller),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Free hint helper banner
                  NomzoCard(
                    padding: const EdgeInsets.all(12),
                    color: NomzoColors.bgCard,
                    borderColor: NomzoColors.emerald.withValues(alpha: 0.6),
                    child: Row(
                      children: [
                        const Text('💡', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Free Hints: ${s.freeHints}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.5,
                                ),
                              ),
                              const Text(
                                '100% free in-game hint refill anytime',
                                style: TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        NomzoButton(
                          label: '+FREE',
                          expand: false,
                          height: 36,
                          fontSize: 12,
                          style: NomzoButtonStyle.green,
                          onPressed: () => _refillHints(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      GameData.developerCredit,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: NomzoColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBadgeButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _IconBadgeButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: NomzoColors.bgCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          SoundService.instance.play(SfxType.tap);
          onTap();
        },
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: NomzoColors.borderPurple, width: 1.5),
          ),
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: NomzoColors.yellow, size: 22),
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final double width;
  final String emoji;
  final String title;
  final String subtitle;
  final Color accent;
  final int badge;
  final VoidCallback onTap;

  const _QuickTile({
    required this.width,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: NomzoCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        borderColor: accent.withValues(alpha: 0.65),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: 0.5)),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (badge > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: NomzoColors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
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
