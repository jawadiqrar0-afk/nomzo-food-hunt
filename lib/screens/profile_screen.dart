import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';
import 'achievements_screen.dart';
import 'help_support_screen.dart';
import 'leaderboard_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final GameController controller;
  const ProfileScreen({super.key, required this.controller});

  Future<void> _editProfile(BuildContext context) async {
    final nameCtrl = TextEditingController(text: controller.state.playerName);
    String pickedAvatar = controller.state.avatarEmoji;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text(
            'Edit Player Profile',
            style: TextStyle(
              color: NomzoColors.yellow,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nickname',
                  style: TextStyle(
                    color: NomzoColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  maxLength: 18,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: NomzoColors.bgDeep,
                    counterStyle: const TextStyle(color: NomzoColors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: NomzoColors.borderPurple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose Avatar',
                  style: TextStyle(
                    color: NomzoColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final av in GameData.avatarChoices)
                      GestureDetector(
                        onTap: () => setDlg(() => pickedAvatar = av),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: pickedAvatar == av
                                ? NomzoColors.yellow.withValues(alpha: 0.25)
                                : NomzoColors.bgDeep,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: pickedAvatar == av
                                  ? NomzoColors.yellow
                                  : NomzoColors.borderPurple,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(av, style: const TextStyle(fontSize: 22)),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: NomzoButton(
                    label: 'CANCEL',
                    style: NomzoButtonStyle.purple,
                    height: 42,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: NomzoButton(
                    label: 'SAVE',
                    style: NomzoButtonStyle.yellow,
                    height: 42,
                    onPressed: () async {
                      await controller.updateProfile(
                        name: nameCtrl.text,
                        avatar: pickedAvatar,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final achReady = controller.claimableAchievementCount;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          TopCurrencyBar(controller: controller),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF4D2394), Color(0xFF281054)],
                      ),
                      border: Border.all(
                        color: NomzoColors.yellow,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: NomzoColors.bgDeep,
                                border: Border.all(
                                  color: NomzoColors.orange,
                                  width: 3,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  s.avatarEmoji,
                                  style: const TextStyle(fontSize: 38),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.playerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'Level ${s.level} Explorer • ${s.xp} XP',
                                    style: const TextStyle(
                                      color: NomzoColors.yellow,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: s.levelProgress,
                                      minHeight: 8,
                                      backgroundColor: NomzoColors.bgDeep,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        NomzoColors.emerald,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _editProfile(context),
                              icon: const Icon(
                                Icons.edit_rounded,
                                color: NomzoColors.yellow,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  const SectionHeader(title: 'Adventure Stats'),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (_, constraints) {
                      final w = (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _StatBox(
                            width: w,
                            emoji: '🍔',
                            label: 'Foods Found',
                            value: '${s.foodsFound}',
                            color: NomzoColors.orange,
                          ),
                          _StatBox(
                            width: w,
                            emoji: '🗺️',
                            label: 'Hunts Cleared',
                            value: '${s.huntsCompleted}',
                            color: NomzoColors.emerald,
                          ),
                          _StatBox(
                            width: w,
                            emoji: '⚔️',
                            label: 'Battles Won',
                            value: '${s.battlesWon}',
                            color: NomzoColors.red,
                          ),
                          _StatBox(
                            width: w,
                            emoji: '🎁',
                            label: 'Boxes Opened',
                            value: '${s.boxesOpened}',
                            color: NomzoColors.yellow,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  const SectionHeader(title: 'Player Hub'),
                  const SizedBox(height: 8),
                  _HubRow(
                    emoji: '🏅',
                    title: 'Achievements & Badges',
                    subtitle:
                        '${s.claimedAchievements.length}/${GameData.achievements.length} claimed',
                    badge: achReady,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            AchievementsScreen(controller: controller),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _HubRow(
                    emoji: '🏆',
                    title: 'Offline Leaderboard',
                    subtitle: 'See your demo rank & rivals',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            LeaderboardScreen(controller: controller),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _HubRow(
                    emoji: '⚙️',
                    title: 'Settings',
                    subtitle: 'Sound, haptics, animations & reset',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SettingsScreen(controller: controller),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _HubRow(
                    emoji: '❓',
                    title: 'Help & Support',
                    subtitle: 'FAQs & Contact Support',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            HelpSupportScreen(controller: controller),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Column(
                      children: [
                        Text(
                          GameData.versionLabel,
                          style: TextStyle(
                            color: NomzoColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          GameData.developerCredit,
                          style: TextStyle(
                            color: NomzoColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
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

class _StatBox extends StatelessWidget {
  final double width;
  final String emoji;
  final String label;
  final String value;
  final Color color;
  const _StatBox({
    required this.width,
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: NomzoCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        borderColor: color.withValues(alpha: 0.6),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NomzoColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

class _HubRow extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final int badge;
  final VoidCallback onTap;

  const _HubRow({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return NomzoCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: NomzoColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (badge > 0)
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: NomzoColors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          const Icon(
            Icons.chevron_right_rounded,
            color: NomzoColors.yellow,
          ),
        ],
      ),
    );
  }
}
