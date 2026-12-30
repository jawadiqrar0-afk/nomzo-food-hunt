import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/game_models.dart';
import '../services/game_controller.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class MysteryBoxesScreen extends StatefulWidget {
  final GameController controller;
  const MysteryBoxesScreen({super.key, required this.controller});

  @override
  State<MysteryBoxesScreen> createState() => _MysteryBoxesScreenState();
}

class _MysteryBoxesScreenState extends State<MysteryBoxesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeCtrl;
  bool _opening = false;
  MysteryReward? _lastReward;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  Future<void> _openBox() async {
    if (_opening || widget.controller.state.mysteryBoxes <= 0) return;
    setState(() {
      _opening = true;
      _lastReward = null;
    });
    await _shakeCtrl.forward(from: 0);
    final reward = await widget.controller.openMysteryBox();
    if (!mounted) return;
    setState(() {
      _opening = false;
      _lastReward = reward;
    });
    if (reward != null) {
      _showRewardDialog(reward);
    }
  }

  void _showRewardDialog(MysteryReward r) {
    final color = r.rarity == 'Epic'
        ? NomzoColors.yellow
        : (r.rarity == 'Rare' ? NomzoColors.cyan : NomzoColors.emerald);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Center(
          child: Text(
            '✨ ${r.rarity.toUpperCase()} LOOT!',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(r.emoji, style: const TextStyle(fontSize: 54)),
            const SizedBox(height: 8),
            Text(
              r.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: NomzoColors.bgDeep,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (r.coins > 0)
                    Text(
                      '+${r.coins} 🪙',
                      style: const TextStyle(
                        color: NomzoColors.yellow,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  if (r.diamonds > 0)
                    Text(
                      '+${r.diamonds} 💎',
                      style: const TextStyle(
                        color: NomzoColors.cyan,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  if (r.xp > 0)
                    Text(
                      '+${r.xp} XP',
                      style: const TextStyle(
                        color: NomzoColors.emerald,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  if (r.hints > 0)
                    Text(
                      '+${r.hints} 💡',
                      style: const TextStyle(
                        color: NomzoColors.orangeLight,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          NomzoButton(
            label: 'COLLECT!',
            style: NomzoButtonStyle.yellow,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _getBoxWithCoins() async {
    final ok = await widget.controller.getBoxWithCoins(cost: 100);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '🎁 Mystery Box added! Tap Open Now to reveal!'
              : 'Need 100 coins to craft a box. Play hunts or claim free gifts!',
        ),
      ),
    );
  }

  Future<void> _claimFreeBox() async {
    await widget.controller.claimFreeTestingBox();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎁 Free Testing Mystery Box collected!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.state;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          TopCurrencyBar(controller: c),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '🎁 MYSTERY BOXES',
                      style: TextStyle(
                        color: NomzoColors.yellow,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Open glowing chests for free coins, gems, XP & hints!',
                      style: TextStyle(
                        color: NomzoColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Chest Hero Container
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF4B218F), Color(0xFF230E44)],
                      ),
                      border: Border.all(
                        color: s.mysteryBoxes > 0
                            ? NomzoColors.yellow
                            : NomzoColors.borderPurple,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: NomzoColors.bgDeep,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: NomzoColors.yellow),
                          ),
                          child: Text(
                            '${s.mysteryBoxes} Box${s.mysteryBoxes == 1 ? '' : 'es'} Ready',
                            style: const TextStyle(
                              color: NomzoColors.yellow,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        AnimatedBuilder(
                          animation: _shakeCtrl,
                          builder: (_, child) {
                            final angle = _opening
                                ? sin(_shakeCtrl.value * pi * 8) * 0.14
                                : 0.0;
                            final scale = _opening
                                ? 1.0 + sin(_shakeCtrl.value * pi) * 0.15
                                : 1.0;
                            return Transform.rotate(
                              angle: angle,
                              child: Transform.scale(scale: scale, child: child),
                            );
                          },
                          child: MascotImage(
                            assetPath: 'assets/images/treasure_box.png',
                            size: 168,
                            animate: s.animationsEnabled && !_opening,
                          ),
                        ),
                        const SizedBox(height: 12),
                        NomzoButton(
                          label: _opening
                              ? 'OPENING...'
                              : (s.mysteryBoxes > 0
                                  ? 'OPEN MYSTERY BOX'
                                  : 'NO BOXES LEFT'),
                          emoji: '✨',
                          style: s.mysteryBoxes > 0
                              ? NomzoButtonStyle.yellow
                              : NomzoButtonStyle.purple,
                          onPressed:
                              (s.mysteryBoxes > 0 && !_opening) ? _openBox : null,
                        ),
                        if (_lastReward != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Last pull: ${_lastReward!.emoji} ${_lastReward!.title} (${_lastReward!.rarity})',
                            style: const TextStyle(
                              color: NomzoColors.emerald,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Free & Coin ways to get more boxes (Zero ads / Zero IAP)
                  NomzoCard(
                    borderColor: NomzoColors.emerald,
                    child: Row(
                      children: [
                        const Text('🎉', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Free Testing Reward Box',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Instant free box for offline testing!',
                                style: TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        NomzoButton(
                          label: 'CLAIM',
                          expand: false,
                          height: 38,
                          fontSize: 12,
                          style: NomzoButtonStyle.green,
                          onPressed: _claimFreeBox,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  NomzoCard(
                    borderColor: NomzoColors.yellow,
                    child: Row(
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Craft Box with Coins',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Trade 100 in-game coins for 1 box',
                                style: TextStyle(
                                  color: NomzoColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        NomzoButton(
                          label: '100 🪙',
                          expand: false,
                          height: 38,
                          fontSize: 12,
                          style: NomzoButtonStyle.orange,
                          onPressed: _getBoxWithCoins,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  NomzoCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniRate(label: 'Common', rate: '52%', color: NomzoColors.emerald),
                        _MiniRate(label: 'Rare', rate: '33%', color: NomzoColors.cyan),
                        _MiniRate(label: 'Epic', rate: '15%', color: NomzoColors.yellow),
                        _MiniRate(
                          label: 'Opened',
                          rate: '${s.boxesOpened}',
                          color: NomzoColors.pink,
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

class _MiniRate extends StatelessWidget {
  final String label;
  final String rate;
  final Color color;
  const _MiniRate({
    required this.label,
    required this.rate,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          rate,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: NomzoColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
