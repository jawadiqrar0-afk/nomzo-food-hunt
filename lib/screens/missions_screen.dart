import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class MissionsScreen extends StatelessWidget {
  final GameController controller;
  const MissionsScreen({super.key, required this.controller});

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
                AppBar(
                  title: const Text('📋 DAILY MISSIONS'),
                  actions: [
                    IconButton(
                      tooltip: 'Reset missions for testing',
                      onPressed: () async {
                        await controller.refreshDailyMissions();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Daily missions refreshed!'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: NomzoColors.yellow,
                      ),
                    ),
                  ],
                ),
                TopCurrencyBar(controller: controller),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                    itemCount: GameData.dailyMissions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final m = GameData.dailyMissions[idx];
                      final progress = controller.missionProgress(m);
                      final claimed = controller.isMissionClaimed(m);
                      final complete = controller.isMissionComplete(m);
                      final ratio = (progress / m.target).clamp(0.0, 1.0);

                      return NomzoCard(
                        borderColor: claimed
                            ? NomzoColors.borderPurple
                            : (complete
                                ? NomzoColors.yellow
                                : NomzoColors.borderPurple),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  m.emoji,
                                  style: const TextStyle(fontSize: 30),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        m.description,
                                        style: const TextStyle(
                                          color: NomzoColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                NomzoButton(
                                  label: claimed
                                      ? 'DONE'
                                      : (complete ? 'CLAIM' : '$progress/${m.target}'),
                                  expand: false,
                                  height: 36,
                                  fontSize: 11.5,
                                  style: claimed
                                      ? NomzoButtonStyle.purple
                                      : (complete
                                          ? NomzoButtonStyle.yellow
                                          : NomzoButtonStyle.purple),
                                  onPressed: (!claimed && complete)
                                      ? () async {
                                          final ok =
                                              await controller.claimMission(m);
                                          if (ok && context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Mission Reward! +${m.rewardCoins} 🪙  +${m.rewardDiamonds} 💎  +${m.rewardXp} XP',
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
                                minHeight: 8,
                                backgroundColor: NomzoColors.bgDeep,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  complete
                                      ? NomzoColors.emerald
                                      : NomzoColors.orange,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              children: [
                                Text(
                                  '🪙 +${m.rewardCoins}',
                                  style: const TextStyle(
                                    color: NomzoColors.yellow,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '💎 +${m.rewardDiamonds}',
                                  style: const TextStyle(
                                    color: NomzoColors.cyan,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '⚡ +${m.rewardXp} XP',
                                  style: const TextStyle(
                                    color: NomzoColors.emerald,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (m.rewardHints > 0)
                                  Text(
                                    '💡 +${m.rewardHints}',
                                    style: const TextStyle(
                                      color: NomzoColors.orangeLight,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                              ],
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
