import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

enum _TileKind { empty, coin, diamond, trap, food }

class _HuntTile {
  final _TileKind kind;
  final FoodItem? food;
  final int bonusValue;
  bool revealed = false;
  bool hinted = false;

  _HuntTile({
    required this.kind,
    this.food,
    this.bonusValue = 0,
  });
}

class TreasureHuntScreen extends StatefulWidget {
  final GameController controller;
  final GameZone zone;

  const TreasureHuntScreen({
    super.key,
    required this.controller,
    required this.zone,
  });

  @override
  State<TreasureHuntScreen> createState() => _TreasureHuntScreenState();
}

class _TreasureHuntScreenState extends State<TreasureHuntScreen>
    with SingleTickerProviderStateMixin {
  late List<_HuntTile> _tiles;
  late Set<String> _foundIds;
  late int _movesLeft;
  int _roundBonusCoins = 0;
  int _combo = 0;
  String _clueBanner = 'Tap tiles to uncover hidden food treasures!';
  bool _roundOver = false;
  late final AnimationController _hintPulseCtrl;

  @override
  void initState() {
    super.initState();
    _hintPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _setupBoard();
  }

  @override
  void dispose() {
    _hintPulseCtrl.dispose();
    super.dispose();
  }

  void _setupBoard() {
    final rng = Random();
    final total = widget.zone.rows * widget.zone.cols;
    final pool = <_HuntTile>[];

    // Place all zone target foods
    for (final f in widget.zone.foods) {
      pool.add(_HuntTile(kind: _TileKind.food, food: f, bonusValue: f.valueCoins));
    }
    // Place spicy chili traps (lose 1 extra move!)
    for (int i = 0; i < widget.zone.trapCount; i++) {
      pool.add(_HuntTile(kind: _TileKind.trap));
    }
    // Place 2 diamond sparkles
    pool.add(_HuntTile(kind: _TileKind.diamond, bonusValue: 2));
    if (total >= 20) {
      pool.add(_HuntTile(kind: _TileKind.diamond, bonusValue: 2));
    }
    // Place 3 coin caches
    for (int i = 0; i < 3; i++) {
      pool.add(_HuntTile(kind: _TileKind.coin, bonusValue: 15 + rng.nextInt(15)));
    }
    // Fill rest with crumb/empty hints
    while (pool.length < total) {
      pool.add(_HuntTile(kind: _TileKind.empty));
    }
    pool.shuffle(rng);

    _tiles = pool;
    _foundIds = {};
    _movesLeft = widget.zone.maxMoves;
    _roundBonusCoins = 0;
    _combo = 0;
    _roundOver = false;
    _clueBanner =
        'Find all ${widget.zone.foods.length} hidden foods in ${widget.zone.name}!';
  }

  int _nearbyFoodCount(int idx) {
    final cols = widget.zone.cols;
    final rows = widget.zone.rows;
    final r = idx ~/ cols;
    final c = idx % cols;
    int count = 0;
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = r + dr;
        final nc = c + dc;
        if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
          final nTile = _tiles[nr * cols + nc];
          if (nTile.kind == _TileKind.food && !nTile.revealed) {
            count++;
          }
        }
      }
    }
    return count;
  }

  Future<void> _tapTile(int index) async {
    if (_roundOver) return;
    final tile = _tiles[index];
    if (tile.revealed) return;

    setState(() {
      tile.revealed = true;
      tile.hinted = false;
      _movesLeft = max(0, _movesLeft - 1);
    });

    if (tile.kind == _TileKind.food && tile.food != null) {
      _combo += 1;
      final bonus = tile.bonusValue + (_combo > 1 ? _combo * 5 : 0);
      _roundBonusCoins += bonus;
      _foundIds.add(tile.food!.id);
      _clueBanner = _combo > 1
          ? '🔥 $_combo x COMBO! Found ${tile.food!.name} (+$bonus 🪙)!'
          : '✨ Found ${tile.food!.name}! (+$bonus 🪙)';
      SoundService.instance.play(SfxType.found);
      await widget.controller.recordFoodFound(bonus);

      if (_foundIds.length == widget.zone.foods.length) {
        _finishRound(won: true);
        return;
      }
    } else if (tile.kind == _TileKind.coin) {
      _combo = 0;
      _roundBonusCoins += tile.bonusValue;
      _clueBanner = '🪙 Bonus coin stash! +${tile.bonusValue} coins!';
      SoundService.instance.play(SfxType.coin);
      await widget.controller.recordBonusCoinTile(tile.bonusValue);
    } else if (tile.kind == _TileKind.diamond) {
      _combo = 0;
      _clueBanner = '💎 Shiny gem! +${tile.bonusValue} diamonds!';
      SoundService.instance.play(SfxType.coin);
      await widget.controller.recordBonusDiamondTile(tile.bonusValue);
    } else if (tile.kind == _TileKind.trap) {
      _combo = 0;
      _movesLeft = max(0, _movesLeft - 1);
      _clueBanner = '🌶️ Spicy Trap! Ouch — lost 1 extra move!';
      SoundService.instance.play(SfxType.damage);
    } else {
      _combo = 0;
      final near = _nearbyFoodCount(index);
      _clueBanner = near > 0
          ? '👃 Sniff sniff... $near hidden food${near > 1 ? 's are' : ' is'} right next door!'
          : '💨 Just crumbs here. Try another corner!';
      SoundService.instance.play(SfxType.tap);
    }

    if (mounted) setState(() {});

    if (_movesLeft <= 0 && _foundIds.length < widget.zone.foods.length) {
      _finishRound(won: false);
    }
  }

  Future<void> _useFreeHint() async {
    if (_roundOver) return;
    final hiddenFoodIndices = <int>[];
    for (int i = 0; i < _tiles.length; i++) {
      if (_tiles[i].kind == _TileKind.food && !_tiles[i].revealed) {
        hiddenFoodIndices.add(i);
      }
    }
    if (hiddenFoodIndices.isEmpty) return;

    if (widget.controller.state.freeHints <= 0) {
      final added = await widget.controller.refillFreeHints();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Free Hint Refill! +$added 💡 ready to use!')),
      );
      setState(() {});
      return;
    }

    final ok = await widget.controller.consumeHint();
    if (!ok || !mounted) return;

    // Pick a food tile not yet hinted
    final unhinted =
        hiddenFoodIndices.where((i) => !_tiles[i].hinted).toList();
    final targetIdx =
        unhinted.isNotEmpty ? unhinted.first : hiddenFoodIndices.first;
    final tile = _tiles[targetIdx];
    final row = (targetIdx ~/ widget.zone.cols) + 1;
    final col = (targetIdx % widget.zone.cols) + 1;

    setState(() {
      tile.hinted = true;
      _clueBanner =
          '💡 Clue: ${tile.food?.clue ?? 'Look closely!'} (Row $row, Col $col)';
    });
  }

  Future<void> _finishRound({required bool won}) async {
    setState(() => _roundOver = true);
    int stars = 0;
    if (won) {
      final ratio = _movesLeft / widget.zone.maxMoves;
      stars = ratio >= 0.4 ? 3 : (ratio >= 0.18 ? 2 : 1);
    }
    final rewards = await widget.controller.completeTreasureHunt(
      zone: widget.zone,
      stars: stars,
      bonusScore: _roundBonusCoins ~/ 2,
      won: won,
    );

    if (!mounted) return;
    final nextIdx = widget.zone.index + 1;
    final hasNextZone = nextIdx < GameData.zones.length;
    final nextZone = hasNextZone ? GameData.zones[nextIdx] : null;
    final nextUnlocked =
        nextZone != null && widget.controller.isZoneUnlocked(nextZone);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Center(
          child: Text(
            won ? '🎉 TREASURE FOUND!' : '😅 OUT OF MOVES!',
            style: TextStyle(
              color: won ? NomzoColors.yellow : NomzoColors.orangeLight,
              fontWeight: FontWeight.w900,
              fontSize: 21,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (won)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < 3; i++)
                    Icon(
                      Icons.star_rounded,
                      size: 38,
                      color: i < stars
                          ? NomzoColors.yellow
                          : NomzoColors.borderPurple,
                    ),
                ],
              )
            else
              const Text('🍔', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 10),
            Text(
              won
                  ? 'You cleared ${widget.zone.name} with $_movesLeft moves left!'
                  : 'You found ${_foundIds.length}/${widget.zone.foods.length} foods. Nice try!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: NomzoColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: NomzoColors.bgDeep,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: NomzoColors.borderPurple),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(
                    '+${rewards['coins']} 🪙',
                    style: const TextStyle(
                      color: NomzoColors.yellow,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if ((rewards['diamonds'] ?? 0) > 0)
                    Text(
                      '+${rewards['diamonds']} 💎',
                      style: const TextStyle(
                        color: NomzoColors.cyan,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  Text(
                    '+${rewards['xp']} XP',
                    style: const TextStyle(
                      color: NomzoColors.emerald,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if ((rewards['boxes'] ?? 0) > 0)
                    const Text(
                      '+1 🎁',
                      style: TextStyle(
                        color: NomzoColors.pink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  if ((rewards['hints'] ?? 0) > 0)
                    Text(
                      '+${rewards['hints']} 💡',
                      style: const TextStyle(
                        color: NomzoColors.emerald,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Column(
            children: [
              if (won && nextUnlocked) ...[
                NomzoButton(
                  label: 'NEXT: ${nextZone.name.toUpperCase()}',
                  emoji: nextZone.emoji,
                  style: NomzoButtonStyle.yellow,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => TreasureHuntScreen(
                          controller: widget.controller,
                          zone: nextZone,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: NomzoButton(
                      label: 'MAP',
                      style: NomzoButtonStyle.purple,
                      height: 44,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NomzoButton(
                      label: 'REPLAY',
                      style: NomzoButtonStyle.orange,
                      height: 44,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        setState(_setupBoard);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final zone = widget.zone;
    final accent = Color(zone.accentColorHex);

    return AnimatedBuilder(
      animation: c,
      builder: (_, _) => Scaffold(
        body: NomzoBackdrop(
          animate: c.state.animationsEnabled,
          child: SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${zone.emoji} ${zone.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Found ${_foundIds.length}/${zone.foods.length} treasures',
                              style: const TextStyle(
                                color: NomzoColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _movesLeft <= 3
                              ? NomzoColors.red.withValues(alpha: 0.28)
                              : NomzoColors.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _movesLeft <= 3
                                ? NomzoColors.red
                                : NomzoColors.yellow,
                            width: 1.6,
                          ),
                        ),
                        child: Text(
                          '👣 $_movesLeft',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Target food tray
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final f in zone.foods)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _foundIds.contains(f.id)
                                ? NomzoColors.emerald.withValues(alpha: 0.25)
                                : NomzoColors.bgCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _foundIds.contains(f.id)
                                  ? NomzoColors.emerald
                                  : NomzoColors.borderPurple,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(f.emoji, style: const TextStyle(fontSize: 15)),
                              const SizedBox(width: 4),
                              Text(
                                f.name,
                                style: TextStyle(
                                  color: _foundIds.contains(f.id)
                                      ? NomzoColors.emerald
                                      : NomzoColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  decoration: _foundIds.contains(f.id)
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Clue Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: NomzoColors.bgDeep.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withValues(alpha: 0.65)),
                    ),
                    child: Text(
                      _clueBanner,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: NomzoColors.yellowLight,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Interactive Treasure Grid
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: AspectRatio(
                        aspectRatio: zone.cols / zone.rows,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _tiles.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: zone.cols,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemBuilder: (_, idx) {
                            final tile = _tiles[idx];
                            return _HuntTileWidget(
                              tile: tile,
                              accent: accent,
                              pulseAnim: _hintPulseCtrl,
                              nearbyHint: tile.revealed &&
                                      tile.kind == _TileKind.empty
                                  ? _nearbyFoodCount(idx)
                                  : -1,
                              onTap: () => _tapTile(idx),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom Hint & Reset Actions
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: NomzoButton(
                          label: c.state.freeHints > 0
                              ? 'FREE HINT (${c.state.freeHints})'
                              : 'REFILL FREE HINTS',
                          emoji: '💡',
                          style: NomzoButtonStyle.green,
                          onPressed: _useFreeHint,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: NomzoButton(
                          label: 'RESTART',
                          emoji: '🔄',
                          style: NomzoButtonStyle.purple,
                          onPressed: () {
                            SoundService.instance.play(SfxType.tap);
                            setState(_setupBoard);
                          },
                        ),
                      ),
                    ],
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

class _HuntTileWidget extends StatelessWidget {
  final _HuntTile tile;
  final Color accent;
  final Animation<double> pulseAnim;
  final int nearbyHint;
  final VoidCallback onTap;

  const _HuntTileWidget({
    required this.tile,
    required this.accent,
    required this.pulseAnim,
    required this.nearbyHint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!tile.revealed) {
      return GestureDetector(
        onTap: onTap,
        child: AnimatedBuilder(
          animation: pulseAnim,
          builder: (_, child) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: tile.hinted
                    ? [
                        NomzoColors.yellow,
                        NomzoColors.orange,
                      ]
                    : [
                        const Color(0xFF53289A),
                        const Color(0xFF331566),
                      ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: tile.hinted
                    ? Colors.white
                    : accent.withValues(alpha: 0.55),
                width: tile.hinted ? 2.5 : 1.5,
              ),
              boxShadow: [
                if (tile.hinted)
                  BoxShadow(
                    color: NomzoColors.yellow
                        .withValues(alpha: 0.35 + 0.4 * pulseAnim.value),
                    blurRadius: 14,
                    spreadRadius: 1,
                  )
                else
                  const BoxShadow(
                    color: Color(0xFF1A0936),
                    offset: Offset(0, 3),
                    blurRadius: 0,
                  ),
              ],
            ),
            child: child,
          ),
          child: Center(
            child: Text(
              tile.hinted ? '✨' : '?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: tile.hinted ? NomzoColors.bgDeep : NomzoColors.yellowLight,
              ),
            ),
          ),
        ),
      );
    }

    // Revealed state
    String symbol = '·';
    Color bg = NomzoColors.bgDeep;
    Color border = NomzoColors.borderPurple;

    switch (tile.kind) {
      case _TileKind.food:
        symbol = tile.food?.emoji ?? '🍔';
        bg = NomzoColors.emerald.withValues(alpha: 0.28);
        border = NomzoColors.emerald;
      case _TileKind.coin:
        symbol = '🪙';
        bg = NomzoColors.yellow.withValues(alpha: 0.22);
        border = NomzoColors.yellow;
      case _TileKind.diamond:
        symbol = '💎';
        bg = NomzoColors.cyan.withValues(alpha: 0.22);
        border = NomzoColors.cyan;
      case _TileKind.trap:
        symbol = '🌶️';
        bg = NomzoColors.red.withValues(alpha: 0.28);
        border = NomzoColors.red;
      case _TileKind.empty:
        symbol = nearbyHint > 0 ? '$nearbyHint' : '•';
        bg = NomzoColors.bgDeep.withValues(alpha: 0.72);
        border = nearbyHint > 0
            ? NomzoColors.orange.withValues(alpha: 0.6)
            : NomzoColors.borderPurple.withValues(alpha: 0.45);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.8),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: tile.kind == _TileKind.empty ? 20 : 28,
              fontWeight: FontWeight.w900,
              color: nearbyHint > 0 ? NomzoColors.yellow : NomzoColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
