import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../services/support_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final GameController controller;
  const SettingsScreen({super.key, required this.controller});

  Future<void> _confirmReset(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Reset Progress?',
          style: TextStyle(
            color: NomzoColors.red,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          'This will clear all local coins, diamonds, XP, unlocked islands, missions, and achievements on this device. This cannot be undone.',
          style: TextStyle(color: NomzoColors.textSecondary, fontSize: 13),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: NomzoButton(
                  label: 'CANCEL',
                  style: NomzoButtonStyle.purple,
                  height: 42,
                  onPressed: () => Navigator.of(ctx).pop(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NomzoButton(
                  label: 'RESET',
                  style: NomzoButtonStyle.red,
                  height: 42,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (yes == true) {
      await controller.resetAllProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Game progress has been reset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final s = controller.state;
        return Scaffold(
          body: NomzoBackdrop(
            animate: s.animationsEnabled,
            child: SafeArea(
              child: Column(
                children: [
                  AppBar(title: const Text('⚙️ SETTINGS')),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                      children: [
                        NomzoCard(
                          child: Column(
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                activeThumbColor: NomzoColors.yellow,
                                title: const Text(
                                  '🔊 Sound Effects',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Offline game audio chimes & battle SFX',
                                  style: TextStyle(
                                    color: NomzoColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                                value: s.soundEnabled,
                                onChanged: controller.setSoundEnabled,
                              ),
                              const Divider(color: NomzoColors.borderPurple),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                activeThumbColor: NomzoColors.yellow,
                                title: const Text(
                                  '📳 Vibration / Haptics',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Tactile pulse on hits, wins, and taps',
                                  style: TextStyle(
                                    color: NomzoColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                                value: s.vibrationEnabled,
                                onChanged: controller.setVibrationEnabled,
                              ),
                              const Divider(color: NomzoColors.borderPurple),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                activeThumbColor: NomzoColors.yellow,
                                title: const Text(
                                  '✨ Game Animations',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Floating mascot, starfield & glow effects',
                                  style: TextStyle(
                                    color: NomzoColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                                value: s.animationsEnabled,
                                onChanged: controller.setAnimationsEnabled,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Testing Build Info Card
                        const NomzoCard(
                          borderColor: NomzoColors.emerald,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '🛡️ Strictly Offline Testing Build',
                                style: TextStyle(
                                  color: NomzoColors.emerald,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                '• Zero advertisements or ad SDKs\n'
                                '• Zero Firebase, backend APIs, or logins\n'
                                '• Zero paid features or subscriptions\n'
                                '• Local data persisted on device',
                                style: TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // WhatsApp Support Button (NO phone number visible!)
                        NomzoButton(
                          label: 'Contact Support',
                          icon: Icons.chat_rounded,
                          style: NomzoButtonStyle.green,
                          onPressed: () => SupportService.openSupport(context),
                        ),
                        const SizedBox(height: 10),
                        NomzoButton(
                          label: 'Reset Game Progress',
                          icon: Icons.delete_forever_rounded,
                          style: NomzoButtonStyle.red,
                          onPressed: () => _confirmReset(context),
                        ),
                        const SizedBox(height: 22),
                        const Center(
                          child: Column(
                            children: [
                              Text(
                                '${GameData.brandName} – ${GameData.brandSubtitle}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: NomzoColors.yellow,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                GameData.versionLabel,
                                style: TextStyle(
                                  color: NomzoColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                GameData.developerCredit,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
