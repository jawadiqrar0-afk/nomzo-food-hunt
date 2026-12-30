import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class AchievementsScreen extends StatelessWidget {
  final GameController controller;
  const AchievementsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) => Scaffold(
        body: NomzoBackdrop(
          animate: controller.state.animationsEnabled,
          child: SafeArea(
            child: Column(
              children: [
                AppBar(title: const Text('🏅 ACHIEVEMENTS')),
                TopCurrencyBar(controller: controller),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                    itemCount: GameData.achievements.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final a = GameData.achievements[idx];
                      final progress = controller.achievementProgress(a);
                      final unlocked = controller.isAchievementUnlocked(a);
                      final claimed = controller.isAchievementClaimed(a);
                      final ratio = (progress / a.target).clamp(0.0, 1.0);

                      return NomzoCard(
                        borderColor: claimed
                            ? NomzoColors.emerald
                            : (unlocked
                                ? NomzoColors.yellow
                                : NomzoColors.borderPurple),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: (unlocked
                                            ? NomzoColors.yellow
                                            : NomzoColors.bgDeep)
                                        .withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: unlocked
                                          ? NomzoColors.yellow
                                          : NomzoColors.borderPurple,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      unlocked ? a.emoji : '🔒',
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        a.description,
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
                                  label: claimed
                                      ? 'OWNED'
                                      : (unlocked
                                          ? 'CLAIM'
                                          : '$progress/${a.target}'),
                                  expand: false,
                                  height: 36,
                                  fontSize: 11,
                                  style: claimed
                                      ? NomzoButtonStyle.green
                                      : (unlocked
                                          ? NomzoButtonStyle.yellow
                                          : NomzoButtonStyle.purple),
                                  onPressed: (unlocked && !claimed)
                                      ? () async {
                                          final ok = await controller
                                              .claimAchievement(a);
                                          if (ok && context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Badge "${a.title}" unlocked! +${a.rewardCoins} 🪙  +${a.rewardDiamonds} 💎  +${a.rewardXp} XP',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      : null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                                backgroundColor: NomzoColors.bgDeep,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  unlocked
                                      ? NomzoColors.emerald
                                      : NomzoColors.orange,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Reward: 🪙 +${a.rewardCoins}   💎 +${a.rewardDiamonds}   ⚡ +${a.rewardXp} XP',
                              style: const TextStyle(
                                color: NomzoColors.yellowLight,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
