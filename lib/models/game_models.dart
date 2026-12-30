import 'dart:convert';

class FoodItem {
  final String id;
  final String name;
  final String emoji;
  final String clue;
  final int valueCoins;

  const FoodItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.clue,
    required this.valueCoins,
  });
}

class BossData {
  final String id;
  final String name;
  final String emoji;
  final String title;
  final int maxHp;
  final int minDamage;
  final int maxDamage;
  final int rewardCoins;
  final int rewardDiamonds;
  final int rewardXp;

  const BossData({
    required this.id,
    required this.name,
    required this.emoji,
    required this.title,
    required this.maxHp,
    required this.minDamage,
    required this.maxDamage,
    required this.rewardCoins,
    required this.rewardDiamonds,
    required this.rewardXp,
  });
}

class GameZone {
  final String id;
  final int index;
  final String name;
  final String subtitle;
  final String emoji;
  final int requiredLevel;
  final int rows;
  final int cols;
  final int maxMoves;
  final int trapCount;
  final int rewardCoins;
  final int rewardDiamonds;
  final int rewardXp;
  final double mapX; // 0..1 normalized
  final double mapY; // 0..1 normalized (top to bottom)
  final int accentColorHex;
  final List<FoodItem> foods;
  final BossData boss;

  const GameZone({
    required this.id,
    required this.index,
    required this.name,
    required this.subtitle,
    required this.emoji,
    required this.requiredLevel,
    required this.rows,
    required this.cols,
    required this.maxMoves,
    required this.trapCount,
    required this.rewardCoins,
    required this.rewardDiamonds,
    required this.rewardXp,
    required this.mapX,
    required this.mapY,
    required this.accentColorHex,
    required this.foods,
    required this.boss,
  });
}

enum MissionType { findFoods, winBattles, openBoxes, useHints, completeHunts }

class DailyMission {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final MissionType type;
  final int target;
  final int rewardCoins;
  final int rewardDiamonds;
  final int rewardXp;
  final int rewardHints;

  const DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.type,
    required this.target,
    required this.rewardCoins,
    required this.rewardDiamonds,
    required this.rewardXp,
    this.rewardHints = 0,
  });
}

enum AchievementMetric {
  foodsFound,
  huntsCompleted,
  battlesWon,
  boxesOpened,
  coinsEarned,
  playerLevel,
  hintsUsed,
  zonesThreeStar,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final AchievementMetric metric;
  final int target;
  final int rewardCoins;
  final int rewardDiamonds;
  final int rewardXp;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.metric,
    required this.target,
    required this.rewardCoins,
    required this.rewardDiamonds,
    required this.rewardXp,
  });
}

class LeaderboardEntry {
  final String name;
  final String avatar;
  final int level;
  final int xp;
  final int coins;
  final int battlesWon;
  final bool isPlayer;

  const LeaderboardEntry({
    required this.name,
    required this.avatar,
    required this.level,
    required this.xp,
    required this.coins,
    required this.battlesWon,
    this.isPlayer = false,
  });
}

class MysteryReward {
  final String title;
  final String rarity;
  final String emoji;
  final int coins;
  final int diamonds;
  final int xp;
  final int hints;

  const MysteryReward({
    required this.title,
    required this.rarity,
    required this.emoji,
    this.coins = 0,
    this.diamonds = 0,
    this.xp = 0,
    this.hints = 0,
  });
}

class PlayerState {
  static const int xpPerLevel = 100;

  String playerName;
  String avatarEmoji;
  int coins;
  int diamonds;
  int xp;
  int freeHints;
  int mysteryBoxes;
  int huntsCompleted;
  int foodsFound;
  int battlesWon;
  int battlesPlayed;
  int boxesOpened;
  int hintsUsed;
  int coinsEarnedTotal;
  int highScore;
  int battleWinStreak;
  Map<String, int> zoneStars; // zoneId -> 0..3
  Map<String, int> missionProgress; // missionId -> progress
  Set<String> missionClaimed;
  String missionDayKey;
  Set<String> claimedAchievements;
  String dailyBonusDate;
  int dailyStreak;
  bool soundEnabled;
  bool vibrationEnabled;
  bool animationsEnabled;

  PlayerState({
    this.playerName = 'Nomzo Hero',
    this.avatarEmoji = '🍔',
    this.coins = 250,
    this.diamonds = 15,
    this.xp = 0,
    this.freeHints = 5,
    this.mysteryBoxes = 2,
    this.huntsCompleted = 0,
    this.foodsFound = 0,
    this.battlesWon = 0,
    this.battlesPlayed = 0,
    this.boxesOpened = 0,
    this.hintsUsed = 0,
    this.coinsEarnedTotal = 250,
    this.highScore = 0,
    this.battleWinStreak = 0,
    Map<String, int>? zoneStars,
    Map<String, int>? missionProgress,
    Set<String>? missionClaimed,
    this.missionDayKey = '',
    Set<String>? claimedAchievements,
    this.dailyBonusDate = '',
    this.dailyStreak = 0,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.animationsEnabled = true,
  })  : zoneStars = zoneStars ?? {'bay': 0},
        missionProgress = missionProgress ?? {},
        missionClaimed = missionClaimed ?? {},
        claimedAchievements = claimedAchievements ?? {};

  int get level => 1 + (xp ~/ xpPerLevel);
  int get xpInCurrentLevel => xp % xpPerLevel;
  double get levelProgress => xpInCurrentLevel / xpPerLevel;
  int get zonesThreeStar =>
      zoneStars.values.where((stars) => stars >= 3).length;

  static int levelFromXp(int xpValue) => 1 + (xpValue ~/ xpPerLevel);

  static String todayKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  bool get canClaimDailyBonus => dailyBonusDate != todayKey();

  Map<String, dynamic> toJson() => {
        'playerName': playerName,
        'avatarEmoji': avatarEmoji,
        'coins': coins,
        'diamonds': diamonds,
        'xp': xp,
        'freeHints': freeHints,
        'mysteryBoxes': mysteryBoxes,
        'huntsCompleted': huntsCompleted,
        'foodsFound': foodsFound,
        'battlesWon': battlesWon,
        'battlesPlayed': battlesPlayed,
        'boxesOpened': boxesOpened,
        'hintsUsed': hintsUsed,
        'coinsEarnedTotal': coinsEarnedTotal,
        'highScore': highScore,
        'battleWinStreak': battleWinStreak,
        'zoneStars': zoneStars,
        'missionProgress': missionProgress,
        'missionClaimed': missionClaimed.toList(),
        'missionDayKey': missionDayKey,
        'claimedAchievements': claimedAchievements.toList(),
        'dailyBonusDate': dailyBonusDate,
        'dailyStreak': dailyStreak,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'animationsEnabled': animationsEnabled,
      };

  String encode() => jsonEncode(toJson());

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    final rawStars = json['zoneStars'];
    final starsMap = <String, int>{};
    if (rawStars is Map) {
      rawStars.forEach((k, v) {
        starsMap[k.toString()] = (v is num) ? v.toInt() : 0;
      });
    }
    final rawMissions = json['missionProgress'];
    final missionsMap = <String, int>{};
    if (rawMissions is Map) {
      rawMissions.forEach((k, v) {
        missionsMap[k.toString()] = (v is num) ? v.toInt() : 0;
      });
    }
    final rawClaimedMissions = json['missionClaimed'];
    final claimedMissionsSet = <String>{};
    if (rawClaimedMissions is List) {
      for (final e in rawClaimedMissions) {
        claimedMissionsSet.add(e.toString());
      }
    }
    final rawAch = json['claimedAchievements'];
    final achSet = <String>{};
    if (rawAch is List) {
      for (final e in rawAch) {
        achSet.add(e.toString());
      }
    }

    return PlayerState(
      playerName: (json['playerName'] as String?)?.trim().isNotEmpty == true
          ? json['playerName'] as String
          : 'Nomzo Hero',
      avatarEmoji: (json['avatarEmoji'] as String?) ?? '🍔',
      coins: (json['coins'] as num?)?.toInt() ?? 250,
      diamonds: (json['diamonds'] as num?)?.toInt() ?? 15,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      freeHints: (json['freeHints'] as num?)?.toInt() ?? 5,
      mysteryBoxes: (json['mysteryBoxes'] as num?)?.toInt() ?? 2,
      huntsCompleted: (json['huntsCompleted'] as num?)?.toInt() ?? 0,
      foodsFound: (json['foodsFound'] as num?)?.toInt() ?? 0,
      battlesWon: (json['battlesWon'] as num?)?.toInt() ?? 0,
      battlesPlayed: (json['battlesPlayed'] as num?)?.toInt() ?? 0,
      boxesOpened: (json['boxesOpened'] as num?)?.toInt() ?? 0,
      hintsUsed: (json['hintsUsed'] as num?)?.toInt() ?? 0,
      coinsEarnedTotal: (json['coinsEarnedTotal'] as num?)?.toInt() ?? 250,
      highScore: (json['highScore'] as num?)?.toInt() ?? 0,
      battleWinStreak: (json['battleWinStreak'] as num?)?.toInt() ?? 0,
      zoneStars: starsMap,
      missionProgress: missionsMap,
      missionClaimed: claimedMissionsSet,
      missionDayKey: (json['missionDayKey'] as String?) ?? '',
      claimedAchievements: achSet,
      dailyBonusDate: (json['dailyBonusDate'] as String?) ?? '',
      dailyStreak: (json['dailyStreak'] as num?)?.toInt() ?? 0,
      soundEnabled: (json['soundEnabled'] as bool?) ?? true,
      vibrationEnabled: (json['vibrationEnabled'] as bool?) ?? true,
      animationsEnabled: (json['animationsEnabled'] as bool?) ?? true,
    );
  }

  factory PlayerState.decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return PlayerState.fromJson(map);
  }
}
