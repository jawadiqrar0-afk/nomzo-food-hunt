import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';
import '../widgets/common_widgets.dart';

class FoodBattleScreen extends StatefulWidget {
  final GameController controller;
  final GameZone? initialBossZone;
  final bool showBackButton;

  const FoodBattleScreen({
    super.key,
    required this.controller,
    this.initialBossZone,
    this.showBackButton = false,
  });

  @override
  State<FoodBattleScreen> createState() => _FoodBattleScreenState();
}

class _FoodBattleScreenState extends State<FoodBattleScreen> {
  final Random _rng = Random();
  late GameZone _selectedZone;
  bool _inBattle = false;
  bool _turnBusy = false;

  int _playerMaxHp = 100;
  int _playerHp = 100;
  int _bossHp = 90;
  int _energy = 0; // 0..100 for Mega Combo!
  bool _shieldActive = false;
  String _bossIntent = 'Quick Bite';
  String _battleLog = 'Pick your move to strike!';
  double _heroOffset = 0;
  double _bossOffset = 0;

  @override
  void initState() {
    super.initState();
    _selectedZone = widget.initialBossZone ?? GameData.zones.first;
    if (widget.initialBossZone != null) {
      _startBattle(_selectedZone);
    }
  }

  void _rollBossIntent() {
    final roll = _rng.nextInt(3);
    _bossIntent = switch (roll) {
      0 => 'Quick Bite',
      1 => 'Heavy Slam!',
      _ => 'Spicy Recharge',
    };
  }

  void _startBattle(GameZone zone) {
    final lvl = widget.controller.state.level;
    SoundService.instance.play(SfxType.tap);
    setState(() {
      _selectedZone = zone;
      _inBattle = true;
      _turnBusy = false;
      _playerMaxHp = 100 + (lvl - 1) * 15;
      _playerHp = _playerMaxHp;
      _bossHp = zone.boss.maxHp;
      _energy = 25;
      _shieldActive = false;
      _rollBossIntent();
      _battleLog = '${zone.boss.name} enters the arena! Strike first!';
    });
  }

  Future<void> _performMove(String move) async {
    if (_turnBusy || !_inBattle) return;
    setState(() => _turnBusy = true);

    final boss = _selectedZone.boss;
    final lvlBonus = (widget.controller.state.level - 1) * 3;
    int dmg = 0;
    String log = '';

    if (move == 'cheese') {
      dmg = 18 + _rng.nextInt(7) + lvlBonus;
      _energy = min(100, _energy + 25);
      log = '🧀 Cheese Blast hits for $dmg damage!';
      SoundService.instance.play(SfxType.hit);
    } else if (move == 'spicy') {
      final crit = _rng.nextInt(100) < 40;
      dmg = (crit ? 32 : 14) + _rng.nextInt(9) + lvlBonus;
      _energy = min(100, _energy + 30);
      log = crit
          ? '🔥 CRITICAL Spicy Crunch! $dmg MASSIVE damage!'
          : '🌶️ Spicy Crunch deals $dmg damage!';
      SoundService.instance.play(crit ? SfxType.found : SfxType.hit);
    } else if (move == 'shield') {
      final heal = 18 + lvlBonus;
      _playerHp = min(_playerMaxHp, _playerHp + heal);
      _shieldActive = true;
      _energy = min(100, _energy + 20);
      log = '🥬 Lettuce Shield! Healed +$heal HP & blocks next hit!';
      SoundService.instance.play(SfxType.hint);
    } else if (move == 'mega' && _energy >= 100) {
      dmg = 46 + _rng.nextInt(14) + lvlBonus * 2;
      _energy = 0;
      log = '💥 MEGA NOMZO COMBO! $dmg SUPER damage!';
      SoundService.instance.play(SfxType.levelUp);
    }

    if (dmg > 0) {
      setState(() {
        _heroOffset = 18;
        _bossOffset = 10;
        _bossHp = max(0, _bossHp - dmg);
        _battleLog = log;
      });
    } else {
      setState(() => _battleLog = log);
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _heroOffset = 0;
      _bossOffset = 0;
    });

    if (_bossHp <= 0) {
      await _endBattle(won: true);
      return;
    }

    // Boss Turn
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (!mounted) return;

    if (_bossIntent == 'Spicy Recharge') {
      final heal = 12 + _selectedZone.index * 3;
      setState(() {
        _bossHp = min(boss.maxHp, _bossHp + heal);
        _battleLog = '${boss.name} snacks up and recovers +$heal HP!';
        _shieldActive = false;
      });
    } else {
      int enemyDmg = boss.minDamage +
          _rng.nextInt(max(1, boss.maxDamage - boss.minDamage + 1));
      if (_bossIntent == 'Heavy Slam!') {
        enemyDmg = (enemyDmg * 1.3).round();
      }
      if (_shieldActive) {
        enemyDmg = max(3, (enemyDmg * 0.35).round());
      }
      SoundService.instance.play(SfxType.damage);
      setState(() {
        _bossOffset = -18;
        _heroOffset = -10;
        _playerHp = max(0, _playerHp - enemyDmg);
        _battleLog = _shieldActive
            ? '🛡️ Shield blocked! ${boss.name} deals only $enemyDmg dmg.'
            : '${boss.emoji} ${boss.name} uses $_bossIntent (-$enemyDmg HP)!';
        _shieldActive = false;
      });
      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!mounted) return;
      setState(() {
        _bossOffset = 0;
        _heroOffset = 0;
      });
    }

    if (_playerHp <= 0) {
      await _endBattle(won: false);
      return;
    }

    setState(() {
      _rollBossIntent();
      _turnBusy = false;
    });
  }

  Future<void> _endBattle({required bool won}) async {
    final rewards = await widget.controller.completeBattle(
      boss: _selectedZone.boss,
      won: won,
    );
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Center(
          child: Text(
            won ? '🏆 VICTORY!' : '💥 DEFEATED!',
            style: TextStyle(
              color: won ? NomzoColors.yellow : NomzoColors.red,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              won ? '🍔🎉' : _selectedZone.boss.emoji,
              style: const TextStyle(fontSize: 46),
            ),
            const SizedBox(height: 8),
            Text(
              won
                  ? 'You defeated ${_selectedZone.boss.name}!\nWin Streak: ${widget.controller.state.battleWinStreak}'
                  : '${_selectedZone.boss.name} won this round. Try using Shield & Mega Combo!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: NomzoColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: NomzoColors.bgDeep,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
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
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: NomzoButton(
                  label: 'ARENA',
                  style: NomzoButtonStyle.purple,
                  height: 44,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() => _inBattle = false);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NomzoButton(
                  label: 'REMATCH',
                  style: NomzoButtonStyle.orange,
                  height: 44,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _startBattle(_selectedZone);
                  },
                ),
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
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          TopCurrencyBar(controller: c),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                if (widget.showBackButton || _inBattle)
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: () {
                      if (_inBattle && widget.initialBossZone == null) {
                        setState(() => _inBattle = false);
                      } else if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                const Expanded(
                  child: Text(
                    '⚔️ FOOD BATTLES',
                    style: TextStyle(
                      color: NomzoColors.yellow,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: NomzoColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: NomzoColors.orange),
                  ),
                  child: Text(
                    '🔥 ${c.state.battleWinStreak} Streak',
                    style: const TextStyle(
                      color: NomzoColors.yellow,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _inBattle ? _buildArenaView() : _buildBossList(c),
          ),
        ],
      ),
    );
  }

  Widget _buildBossList(GameController c) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
      itemCount: GameData.zones.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final zone = GameData.zones[idx];
        final boss = zone.boss;
        final unlocked = c.isZoneUnlocked(zone);
        final accent = Color(zone.accentColorHex);

        return NomzoCard(
          borderColor: unlocked ? accent : NomzoColors.borderPurple,
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent, width: 1.8),
                ),
                child: Center(
                  child: Text(
                    unlocked ? boss.emoji : '🔒',
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      boss.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                      ),
                    ),
                    Text(
                      '${boss.title} • ${boss.maxHp} HP',
                      style: const TextStyle(
                        color: NomzoColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      unlocked
                          ? '🪙 +${boss.rewardCoins}   💎 +${boss.rewardDiamonds}   ⚡ +${boss.rewardXp} XP'
                          : 'Unlocks at Player Level ${zone.requiredLevel}',
                      style: TextStyle(
                        color: unlocked ? NomzoColors.yellow : NomzoColors.orangeLight,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              NomzoButton(
                label: unlocked ? 'FIGHT' : 'LVL ${zone.requiredLevel}',
                expand: false,
                height: 40,
                fontSize: 12,
                style: unlocked ? NomzoButtonStyle.red : NomzoButtonStyle.purple,
                onPressed: unlocked ? () => _startBattle(zone) : null,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArenaView() {
    final boss = _selectedZone.boss;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
      child: Column(
        children: [
          // Fighters Arena Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF471E7A), Color(0xFF230E45)],
              ),
              border: Border.all(
                color: NomzoColors.orange.withValues(alpha: 0.8),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Boss telegraph badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: NomzoColors.red.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: NomzoColors.red),
                  ),
                  child: Text(
                    'Next Move: $_bossIntent',
                    style: const TextStyle(
                      color: NomzoColors.yellowLight,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Hero
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        transform: Matrix4.translationValues(_heroOffset, 0, 0),
                        child: Column(
                          children: [
                            const Text('🍔', style: TextStyle(fontSize: 58)),
                            const SizedBox(height: 4),
                            Text(
                              widget.controller.state.playerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _HpBar(
                              current: _playerHp,
                              max: _playerMaxHp,
                              color: NomzoColors.emerald,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        'VS',
                        style: TextStyle(
                          color: NomzoColors.yellow,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    // Boss
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        transform: Matrix4.translationValues(_bossOffset, 0, 0),
                        child: Column(
                          children: [
                            Text(boss.emoji, style: const TextStyle(fontSize: 58)),
                            const SizedBox(height: 4),
                            Text(
                              boss.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _HpBar(
                              current: _bossHp,
                              max: boss.maxHp,
                              color: NomzoColors.red,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Energy bar
                Row(
                  children: [
                    const Text(
                      '⚡ ENERGY',
                      style: TextStyle(
                        color: NomzoColors.cyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _energy / 100.0,
                          minHeight: 10,
                          backgroundColor: NomzoColors.bgDeep,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _energy >= 100
                                ? NomzoColors.yellow
                                : NomzoColors.cyan,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$_energy%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Battle Log
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: NomzoColors.bgDeep,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: NomzoColors.borderPurple),
            ),
            child: Text(
              _battleLog,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: NomzoColors.yellowLight,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: NomzoButton(
                  label: 'CHEESE BLAST',
                  emoji: '🧀',
                  style: NomzoButtonStyle.orange,
                  onPressed: _turnBusy ? null : () => _performMove('cheese'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NomzoButton(
                  label: 'SPICY CRUNCH',
                  emoji: '🌶️',
                  style: NomzoButtonStyle.red,
                  onPressed: _turnBusy ? null : () => _performMove('spicy'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: NomzoButton(
                  label: 'LETTUCE SHIELD',
                  emoji: '🥬',
                  style: NomzoButtonStyle.green,
                  onPressed: _turnBusy ? null : () => _performMove('shield'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NomzoButton(
                  label: _energy >= 100 ? 'MEGA COMBO!' : 'CHARGE ($_energy%)',
                  emoji: '💥',
                  style: _energy >= 100
                      ? NomzoButtonStyle.yellow
                      : NomzoButtonStyle.purple,
                  onPressed: (!_turnBusy && _energy >= 100)
                      ? () => _performMove('mega')
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HpBar extends StatelessWidget {
  final int current;
  final int max;
  final Color color;

  const _HpBar({
    required this.current,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: NomzoColors.bgDeep,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$current / $max HP',
          style: const TextStyle(
            color: NomzoColors.textSecondary,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
