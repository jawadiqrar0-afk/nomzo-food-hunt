import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import 'sound_service.dart';

class GameController extends ChangeNotifier {
  static const String _storageKey = 'nomzo_player_state_v1';
  final Random _rng = Random();

  SharedPreferences? _prefs;
  PlayerState state = PlayerState();
  bool isLoaded = false;

  /// Populated when a player levels up; UI listens & clears it after showing celebration.
  int? pendingLevelUp;

  Future<void> init({SharedPreferences? prefsOverride}) async {
    _prefs = prefsOverride ?? await SharedPreferences.getInstance();
    final raw = _prefs?.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        state = PlayerState.decode(raw);
      } catch (_) {
        state = PlayerState();
      }
    } else {
      state = PlayerState();
    }
    _ensureMissionDayReset();
    _syncSoundPrefs();
    isLoaded = true;
    await _persist();
    notifyListeners();
  }

  void _ensureMissionDayReset() {
    final today = PlayerState.todayKey();
    if (state.missionDayKey != today) {
      state.missionDayKey = today;
      state.missionProgress = {};
      state.missionClaimed = {};
    }
  }

  void _syncSoundPrefs() {
    SoundService.instance.soundEnabled = state.soundEnabled;
    SoundService.instance.vibrationEnabled = state.vibrationEnabled;
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    await _prefs!.setString(_storageKey, state.encode());
  }

  Future<void> _saveAndNotify() async {
    await _persist();
    notifyListeners();
  }

  void clearLevelUpNotice() {
    if (pendingLevelUp != null) {
      pendingLevelUp = null;
      notifyListeners();
    }
  }

  void _addRewards({
    int coins = 0,
    int diamonds = 0,
    int xp = 0,
    int hints = 0,
    int boxes = 0,
  }) {
    final prevLevel = state.level;
    state.coins += coins;
    if (coins > 0) state.coinsEarnedTotal += coins;
    state.diamonds += diamonds;
    state.xp += xp;
    state.freeHints += hints;
    state.mysteryBoxes += boxes;
    state.highScore = max(state.highScore, state.xp * 10 + state.coinsEarnedTotal);

    if (state.level > prevLevel) {
      pendingLevelUp = state.level;
      // Free level-up bonus reward!
      state.coins += 50 * state.level;
      state.coinsEarnedTotal += 50 * state.level;
      state.diamonds += 3;
      state.mysteryBoxes += 1;
      state.freeHints += 2;
      SoundService.instance.play(SfxType.levelUp);
    }
  }

  void _incrementMission(MissionType type, int amount) {
    _ensureMissionDayReset();
    for (final m in GameData.dailyMissions) {
      if (m.type == type && !state.missionClaimed.contains(m.id)) {
        final cur = state.missionProgress[m.id] ?? 0;
        state.missionProgress[m.id] = min(m.target, cur + amount);
      }
    }
  }

  bool isZoneUnlocked(GameZone zone) {
    return state.level >= zone.requiredLevel;
  }

  int getZoneStars(String zoneId) => state.zoneStars[zoneId] ?? 0;

  // --- Daily Free Bonus (NO ADS) ---
  Future<Map<String, int>?> claimDailyBonus() async {
    if (!state.canClaimDailyBonus) return null;
    final today = PlayerState.todayKey();
    state.dailyBonusDate = today;
    state.dailyStreak = min(7, state.dailyStreak + 1);
    final coins = 60 + (state.dailyStreak * 15);
    final diamonds = 2 + (state.dailyStreak >= 3 ? 2 : 0);
    const hints = 2;
    const xp = 25;
    _addRewards(coins: coins, diamonds: diamonds, xp: xp, hints: hints, boxes: 1);
    SoundService.instance.play(SfxType.chestOpen);
    await _saveAndNotify();
    return {
      'coins': coins,
      'diamonds': diamonds,
      'hints': hints,
      'xp': xp,
      'boxes': 1,
    };
  }

  // --- Free Hint System (NO ADS) ---
  Future<bool> consumeHint() async {
    if (state.freeHints <= 0) return false;
    state.freeHints -= 1;
    state.hintsUsed += 1;
    _incrementMission(MissionType.useHints, 1);
    SoundService.instance.play(SfxType.hint);
    await _saveAndNotify();
    return true;
  }

  Future<int> refillFreeHints() async {
    final added = state.freeHints < 3 ? 3 : 2;
    state.freeHints += added;
    SoundService.instance.play(SfxType.coin);
    await _saveAndNotify();
    return added;
  }

  // --- Treasure Hunt Results ---
  Future<void> recordFoodFound(int bonusCoins) async {
    state.foodsFound += 1;
    _incrementMission(MissionType.findFoods, 1);
    _addRewards(coins: bonusCoins, xp: 6);
    await _saveAndNotify();
  }

  Future<void> recordBonusCoinTile(int coins) async {
    _addRewards(coins: coins, xp: 2);
    await _saveAndNotify();
  }

  Future<void> recordBonusDiamondTile(int diamonds) async {
    _addRewards(diamonds: diamonds, xp: 5);
    await _saveAndNotify();
  }

  Future<Map<String, int>> completeTreasureHunt({
    required GameZone zone,
    required int stars,
    required int bonusScore,
    required bool won,
  }) async {
    final prevStars = state.zoneStars[zone.id] ?? 0;
    if (won) {
      state.huntsCompleted += 1;
      state.zoneStars[zone.id] = max(prevStars, stars);
      _incrementMission(MissionType.completeHunts, 1);

      final earnedCoins = zone.rewardCoins + (stars * 20) + bonusScore;
      final earnedDiamonds = zone.rewardDiamonds + (stars == 3 ? 2 : 0);
      final earnedXp = zone.rewardXp + (stars * 12);
      final earnedBox = (stars >= 2 || state.huntsCompleted % 2 == 1) ? 1 : 0;

      _addRewards(
        coins: earnedCoins,
        diamonds: earnedDiamonds,
        xp: earnedXp,
        boxes: earnedBox,
        hints: stars == 3 ? 1 : 0,
      );
      SoundService.instance.play(SfxType.win);
      await _saveAndNotify();
      return {
        'coins': earnedCoins,
        'diamonds': earnedDiamonds,
        'xp': earnedXp,
        'boxes': earnedBox,
        'hints': stars == 3 ? 1 : 0,
      };
    } else {
      // Friendly consolation reward so testing feels encouraging!
      const consolationCoins = 20;
      const consolationXp = 15;
      _addRewards(coins: consolationCoins, xp: consolationXp);
      SoundService.instance.play(SfxType.lose);
      await _saveAndNotify();
      return {
        'coins': consolationCoins,
        'diamonds': 0,
        'xp': consolationXp,
        'boxes': 0,
        'hints': 0,
      };
    }
  }

  // --- Food Battle Results ---
  Future<Map<String, int>> completeBattle({
    required BossData boss,
    required bool won,
  }) async {
    state.battlesPlayed += 1;
    if (won) {
      state.battlesWon += 1;
      state.battleWinStreak += 1;
      _incrementMission(MissionType.winBattles, 1);
      final streakBonus = min(60, state.battleWinStreak * 10);
      final earnedCoins = boss.rewardCoins + streakBonus;
      final earnedBox = 1;
      _addRewards(
        coins: earnedCoins,
        diamonds: boss.rewardDiamonds,
        xp: boss.rewardXp,
        boxes: earnedBox,
      );
      SoundService.instance.play(SfxType.win);
      await _saveAndNotify();
      return {
        'coins': earnedCoins,
        'diamonds': boss.rewardDiamonds,
        'xp': boss.rewardXp,
        'boxes': earnedBox,
      };
    } else {
      state.battleWinStreak = 0;
      const consolationCoins = 15;
      const consolationXp = 12;
      _addRewards(coins: consolationCoins, xp: consolationXp);
      SoundService.instance.play(SfxType.lose);
      await _saveAndNotify();
      return {
        'coins': consolationCoins,
        'diamonds': 0,
        'xp': consolationXp,
        'boxes': 0,
      };
    }
  }

  // --- Mystery Boxes (Free gameplay economy, ZERO ads or IAP) ---
  Future<MysteryReward?> openMysteryBox() async {
    if (state.mysteryBoxes <= 0) return null;
    state.mysteryBoxes -= 1;
    state.boxesOpened += 1;
    _incrementMission(MissionType.openBoxes, 1);

    final roll = _rng.nextInt(100);
    MysteryReward reward;
    if (roll < 15) {
      // Epic
      reward = GameData.mysteryLootPool[4 + _rng.nextInt(2)];
    } else if (roll < 48) {
      // Rare
      reward = GameData.mysteryLootPool[2 + _rng.nextInt(2)];
    } else {
      // Common
      reward = GameData.mysteryLootPool[_rng.nextInt(2)];
    }

    _addRewards(
      coins: reward.coins,
      diamonds: reward.diamonds,
      xp: reward.xp,
      hints: reward.hints,
    );
    SoundService.instance.play(SfxType.chestOpen);
    await _saveAndNotify();
    return reward;
  }

  Future<bool> getBoxWithCoins({int cost = 100}) async {
    if (state.coins < cost) return false;
    state.coins -= cost;
    state.mysteryBoxes += 1;
    SoundService.instance.play(SfxType.coin);
    await _saveAndNotify();
    return true;
  }

  Future<void> claimFreeTestingBox() async {
    state.mysteryBoxes += 1;
    SoundService.instance.play(SfxType.coin);
    await _saveAndNotify();
  }

  // --- Missions ---
  int missionProgress(DailyMission m) {
    _ensureMissionDayReset();
    return state.missionProgress[m.id] ?? 0;
  }

  bool isMissionClaimed(DailyMission m) => state.missionClaimed.contains(m.id);

  bool isMissionComplete(DailyMission m) => missionProgress(m) >= m.target;

  Future<bool> claimMission(DailyMission m) async {
    if (!isMissionComplete(m) || isMissionClaimed(m)) return false;
    state.missionClaimed.add(m.id);
    _addRewards(
      coins: m.rewardCoins,
      diamonds: m.rewardDiamonds,
      xp: m.rewardXp,
      hints: m.rewardHints,
    );
    SoundService.instance.play(SfxType.coin);
    await _saveAndNotify();
    return true;
  }

  Future<void> refreshDailyMissions() async {
    state.missionProgress = {};
    state.missionClaimed = {};
    SoundService.instance.play(SfxType.tap);
    await _saveAndNotify();
  }

  int get claimableMissionCount => GameData.dailyMissions
      .where((m) => isMissionComplete(m) && !isMissionClaimed(m))
      .length;

  // --- Achievements ---
  int achievementProgress(Achievement a) {
    switch (a.metric) {
      case AchievementMetric.foodsFound:
        return state.foodsFound;
      case AchievementMetric.huntsCompleted:
        return state.huntsCompleted;
      case AchievementMetric.battlesWon:
        return state.battlesWon;
      case AchievementMetric.boxesOpened:
        return state.boxesOpened;
      case AchievementMetric.coinsEarned:
        return state.coinsEarnedTotal;
      case AchievementMetric.playerLevel:
        return state.level;
      case AchievementMetric.hintsUsed:
        return state.hintsUsed;
      case AchievementMetric.zonesThreeStar:
        return state.zonesThreeStar;
    }
  }

  bool isAchievementClaimed(Achievement a) =>
      state.claimedAchievements.contains(a.id);

  bool isAchievementUnlocked(Achievement a) =>
      achievementProgress(a) >= a.target;

  Future<bool> claimAchievement(Achievement a) async {
    if (!isAchievementUnlocked(a) || isAchievementClaimed(a)) return false;
    state.claimedAchievements.add(a.id);
    _addRewards(
      coins: a.rewardCoins,
      diamonds: a.rewardDiamonds,
      xp: a.rewardXp,
    );
    SoundService.instance.play(SfxType.win);
    await _saveAndNotify();
    return true;
  }

  int get claimableAchievementCount => GameData.achievements
      .where((a) => isAchievementUnlocked(a) && !isAchievementClaimed(a))
      .length;

  // --- Leaderboard (Offline Demo + Live Player Ranking) ---
  List<LeaderboardEntry> buildLeaderboard({String sortBy = 'xp'}) {
    final entries = <LeaderboardEntry>[
      ...GameData.demoLeaders,
      LeaderboardEntry(
        name: '${state.playerName} (You)',
        avatar: state.avatarEmoji,
        level: state.level,
        xp: state.xp,
        coins: state.coins,
        battlesWon: state.battlesWon,
        isPlayer: true,
      ),
    ];
    entries.sort((a, b) {
      switch (sortBy) {
        case 'coins':
          return b.coins.compareTo(a.coins);
        case 'battles':
          return b.battlesWon.compareTo(a.battlesWon);
        default:
          return b.xp.compareTo(a.xp);
      }
    });
    return entries;
  }

  // --- Profile & Settings ---
  Future<void> updateProfile({String? name, String? avatar}) async {
    if (name != null && name.trim().isNotEmpty) {
      state.playerName = name.trim().substring(0, min(18, name.trim().length));
    }
    if (avatar != null && avatar.isNotEmpty) {
      state.avatarEmoji = avatar;
    }
    SoundService.instance.play(SfxType.tap);
    await _saveAndNotify();
  }

  Future<void> setSoundEnabled(bool value) async {
    state.soundEnabled = value;
    _syncSoundPrefs();
    if (value) SoundService.instance.play(SfxType.tap);
    await _saveAndNotify();
  }

  Future<void> setVibrationEnabled(bool value) async {
    state.vibrationEnabled = value;
    _syncSoundPrefs();
    await _saveAndNotify();
  }

  Future<void> setAnimationsEnabled(bool value) async {
    state.animationsEnabled = value;
    await _saveAndNotify();
  }

  Future<void> resetAllProgress() async {
    state = PlayerState(
      soundEnabled: state.soundEnabled,
      vibrationEnabled: state.vibrationEnabled,
      animationsEnabled: state.animationsEnabled,
    );
    _ensureMissionDayReset();
    pendingLevelUp = null;
    SoundService.instance.play(SfxType.tap);
    await _saveAndNotify();
  }
}
