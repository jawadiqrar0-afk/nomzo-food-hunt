import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/game_controller.dart';
import '../services/support_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class HelpSupportScreen extends StatelessWidget {
  final GameController controller;
  const HelpSupportScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NomzoBackdrop(
        animate: controller.state.animationsEnabled,
        child: SafeArea(
          child: Column(
            children: [
              AppBar(title: const Text('❓ HELP & SUPPORT')),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                  children: [
                    // WhatsApp Support Hero Card (NO phone number displayed!)
                    NomzoCard(
                      borderColor: NomzoColors.emerald,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('💬', style: TextStyle(fontSize: 40)),
                          const SizedBox(height: 6),
                          const Text(
                            'Need Help or Have Feedback?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Reach our team directly via WhatsApp for testing feedback, bug reports, or questions.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: NomzoColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          NomzoButton(
                            label: 'Contact Support',
                            icon: Icons.chat_rounded,
                            style: NomzoButtonStyle.green,
                            onPressed: () =>
                                SupportService.openSupport(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const SectionHeader(title: 'Frequently Asked Questions'),
                    const SizedBox(height: 8),
                    for (final faq in GameData.faqs) ...[
                      NomzoCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          iconColor: NomzoColors.yellow,
                          collapsedIconColor: NomzoColors.yellow,
                          title: Text(
                            faq['q'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                faq['a'] ?? '',
                                style: const TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 12.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 16),
                    const Center(
                      child: Column(
                        children: [
                          Text(
                            GameData.versionLabel,
                            style: TextStyle(
                              color: NomzoColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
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
  }
}
