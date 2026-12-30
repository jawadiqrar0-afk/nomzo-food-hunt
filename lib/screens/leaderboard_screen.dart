import 'package:material_ui/material_ui.dart';
import '../models/game_models.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  final GameController controller;
  const LeaderboardScreen({super.key, required this.controller});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _sortBy = 'xp';

  String _metricLabel(LeaderboardEntry e) {
    switch (_sortBy) {
      case 'coins':
        return '${e.coins} 🪙';
      case 'battles':
        return '${e.battlesWon} Wins';
      default:
        return '${e.xp} XP';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (_, _) {
        final entries = widget.controller.buildLeaderboard(sortBy: _sortBy);
        final top3 = entries.take(3).toList();
        return Scaffold(
          body: NomzoBackdrop(
            animate: widget.controller.state.animationsEnabled,
            child: SafeArea(
              child: Column(
                children: [
                  AppBar(title: const Text('🏆 LEADERBOARD')),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'Offline Demo Rankings • Updated Live With Your Progress',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: NomzoColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Filter chips
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        _FilterBtn(
                          label: '⚡ XP',
                          active: _sortBy == 'xp',
                          onTap: () {
                            SoundService.instance.play(SfxType.tap);
                            setState(() => _sortBy = 'xp');
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterBtn(
                          label: '🪙 Coins',
                          active: _sortBy == 'coins',
                          onTap: () {
                            SoundService.instance.play(SfxType.tap);
                            setState(() => _sortBy = 'coins');
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterBtn(
                          label: '⚔️ Battles',
                          active: _sortBy == 'battles',
                          onTap: () {
                            SoundService.instance.play(SfxType.tap);
                            setState(() => _sortBy = 'battles');
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Top 3 Podium
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (top3.length > 1)
                          Expanded(
                            child: _PodiumTile(
                              entry: top3[1],
                              rank: 2,
                              metric: _metricLabel(top3[1]),
                              height: 124,
                              color: const Color(0xFFD1D8E0),
                            ),
                          ),
                        const SizedBox(width: 8),
                        if (top3.isNotEmpty)
                          Expanded(
                            child: _PodiumTile(
                              entry: top3[0],
                              rank: 1,
                              metric: _metricLabel(top3[0]),
                              height: 140,
                              color: NomzoColors.yellow,
                            ),
                          ),
                        const SizedBox(width: 8),
                        if (top3.length > 2)
                          Expanded(
                            child: _PodiumTile(
                              entry: top3[2],
                              rank: 3,
                              metric: _metricLabel(top3[2]),
                              height: 112,
                              color: const Color(0xFFCD7F32),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final e = entries[idx];
                        return NomzoCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          color: e.isPlayer
                              ? const Color(0xFF472089)
                              : NomzoColors.bgCard,
                          borderColor: e.isPlayer
                              ? NomzoColors.yellow
                              : NomzoColors.borderPurple,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '#${idx + 1}',
                                  style: TextStyle(
                                    color: idx < 3
                                        ? NomzoColors.yellow
                                        : NomzoColors.textMuted,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Text(
                                e.avatar,
                                style: const TextStyle(fontSize: 22),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: e.isPlayer
                                            ? NomzoColors.yellow
                                            : Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      'Level ${e.level}',
                                      style: const TextStyle(
                                        color: NomzoColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _metricLabel(e),
                                style: const TextStyle(
                                  color: NomzoColors.emerald,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.5,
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
        );
      },
    );
  }
}

class _FilterBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [NomzoColors.orange, NomzoColors.yellow],
                  )
                : null,
            color: active ? null : NomzoColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? Colors.white : NomzoColors.borderPurple,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? NomzoColors.bgDeep : NomzoColors.textSecondary,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PodiumTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final String metric;
  final double height;
  final Color color;

  const _PodiumTile({
    required this.entry,
    required this.rank,
    required this.metric,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: NomzoColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(rank == 1 ? '👑' : '#$rank', style: const TextStyle(fontSize: 14)),
          Text(entry.avatar, style: const TextStyle(fontSize: 24)),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            metric,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
