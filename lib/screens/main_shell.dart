import 'package:material_ui/material_ui.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';
import 'food_battle_screen.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'mystery_boxes_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  final GameController controller;
  const MainShell({super.key, required this.controller});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  bool _showingLevelUp = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onStateChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    if (!mounted) return;
    final lvl = widget.controller.pendingLevelUp;
    if (lvl != null && !_showingLevelUp) {
      _showingLevelUp = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.controller.clearLevelUpNotice();
        _showLevelUpDialog(lvl);
      });
    }
  }

  Future<void> _showLevelUpDialog(int newLevel) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: const Center(
          child: Text(
            '🎉 LEVEL UP! 🎉',
            style: TextStyle(
              color: NomzoColors.yellow,
              fontWeight: FontWeight.w900,
              fontSize: 24,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [NomzoColors.yellow, NomzoColors.orange],
                ),
                boxShadow: [
                  BoxShadow(
                    color: NomzoColors.orange.withValues(alpha: 0.6),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$newLevel',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: NomzoColors.bgDeep,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'You reached Level $newLevel!',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bonus: +${50 * newLevel} 🪙  •  +3 💎  •  +2 💡  •  +1 🎁',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: NomzoColors.emerald,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'New islands & bosses may now be unlocked on the Map!',
              textAlign: TextAlign.center,
              style: TextStyle(color: NomzoColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
        actions: [
          NomzoButton(
            label: 'AWESOME!',
            style: NomzoButtonStyle.yellow,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
    _showingLevelUp = false;
  }

  void _selectTab(int idx) {
    if (_tabIndex == idx) return;
    SoundService.instance.play(SfxType.tap);
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (_, _) {
        final c = widget.controller;
        final pages = [
          HomeScreen(
            controller: c,
            onNavigateTab: _selectTab,
          ),
          MapScreen(controller: c),
          FoodBattleScreen(controller: c),
          MysteryBoxesScreen(controller: c),
          ProfileScreen(controller: c),
        ];

        final claimableBoxes = c.state.mysteryBoxes;

        return Scaffold(
          body: NomzoBackdrop(
            animate: c.state.animationsEnabled,
            child: IndexedStack(
              index: _tabIndex,
              children: pages,
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF16092C),
              border: Border(
                top: BorderSide(color: NomzoColors.borderPurple, width: 1.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      emoji: '🏠',
                      label: 'Home',
                      active: _tabIndex == 0,
                      badge: c.claimableMissionCount,
                      onTap: () => _selectTab(0),
                    ),
                    _NavItem(
                      emoji: '🗺️',
                      label: 'Map',
                      active: _tabIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                    _NavItem(
                      emoji: '⚔️',
                      label: 'Battle',
                      active: _tabIndex == 2,
                      onTap: () => _selectTab(2),
                    ),
                    _NavItem(
                      emoji: '🎁',
                      label: 'Boxes',
                      active: _tabIndex == 3,
                      badge: claimableBoxes,
                      onTap: () => _selectTab(3),
                    ),
                    _NavItem(
                      emoji: '👤',
                      label: 'Profile',
                      active: _tabIndex == 4,
                      badge: c.claimableAchievementCount,
                      onTap: () => _selectTab(4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final String emoji;
  final String label;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  const _NavItem({
    required this.emoji,
    required this.label,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [Color(0xFFFF8800), Color(0xFFFFC300)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(emoji, style: TextStyle(fontSize: active ? 20 : 18)),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: active ? NomzoColors.bgDeep : NomzoColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (badge > 0)
                Positioned(
                  right: 6,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: NomzoColors.red,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Text(
                      badge > 9 ? '9+' : '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
