import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nomzo/data/game_data.dart';
import 'package:nomzo/screens/achievements_screen.dart';
import 'package:nomzo/screens/help_support_screen.dart';
import 'package:nomzo/screens/leaderboard_screen.dart';
import 'package:nomzo/screens/main_shell.dart';
import 'package:nomzo/screens/missions_screen.dart';
import 'package:nomzo/screens/settings_screen.dart';
import 'package:nomzo/screens/treasure_hunt_screen.dart';
import 'package:nomzo/services/game_controller.dart';
import 'package:nomzo/services/sound_service.dart';
import 'package:nomzo/theme/nomzo_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<GameController> _makeController() async {
  SoundService.instance.disabledForTesting = true;
  SharedPreferences.setMockInitialValues({});
  final c = GameController();
  await c.init();
  // Disable continuous ambient animations in widget tests so pump settles cleanly
  await c.setAnimationsEnabled(false);
  return c;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: NomzoTheme.buildTheme(),
    home: child,
  );
}

void main() {
  test('Progress persists across simulated restart', () async {
    SharedPreferences.setMockInitialValues({});
    SoundService.instance.disabledForTesting = true;

    final c1 = GameController();
    await c1.init();
    final initialCoins = c1.state.coins;

    await c1.recordFoodFound(30);
    await c1.claimDailyBonus();
    final reward = await c1.openMysteryBox();
    expect(reward, isNotNull);
    expect(c1.state.coins, greaterThan(initialCoins));

    // Simulate restarting the app with a brand-new GameController reading same SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final c2 = GameController();
    await c2.init(prefsOverride: prefs);

    expect(c2.state.coins, equals(c1.state.coins));
    expect(c2.state.diamonds, equals(c1.state.diamonds));
    expect(c2.state.xp, equals(c1.state.xp));
    expect(c2.state.foodsFound, equals(1));
    expect(c2.state.boxesOpened, equals(1));
    expect(c2.state.canClaimDailyBonus, isFalse);
  });

  test('XP unlocks new zones and levels up automatically', () async {
    final c = await _makeController();
    final zone2 = GameData.zones[1]; // Pizza Volcano requires Level 2
    expect(c.isZoneUnlocked(zone2), isFalse);

    await c.completeTreasureHunt(
      zone: GameData.zones.first,
      stars: 3,
      bonusScore: 20,
      won: true,
    );
    await c.completeBattle(boss: GameData.zones.first.boss, won: true);

    expect(c.state.level, greaterThanOrEqualTo(2));
    expect(c.isZoneUnlocked(zone2), isTrue);
    expect(c.pendingLevelUp, isNotNull);
  });

  test('Free missions, hints, and achievements work without ads', () async {
    final c = await _makeController();
    final initialHints = c.state.freeHints;
    expect(await c.consumeHint(), isTrue);
    expect(c.state.freeHints, equals(initialHints - 1));
    await c.refillFreeHints();
    expect(c.state.freeHints, greaterThan(initialHints - 1));

    // Complete "Smart Scout" (use 2 hints)
    expect(await c.consumeHint(), isTrue);
    final hintMission = GameData.dailyMissions.firstWhere((m) => m.id == 'm_use_hint');
    expect(c.isMissionComplete(hintMission), isTrue);
    final coinsBefore = c.state.coins;
    expect(await c.claimMission(hintMission), isTrue);
    expect(c.state.coins, greaterThan(coinsBefore));

    // First Bite achievement unlocks after finding 1 food
    await c.recordFoodFound(25);
    final firstBite = GameData.achievements.firstWhere((a) => a.id == 'a_first_bite');
    expect(c.isAchievementUnlocked(firstBite), isTrue);
    expect(await c.claimAchievement(firstBite), isTrue);
  });

  testWidgets('Help & Support shows Contact Support and hides phone number', (tester) async {
    final c = await _makeController();
    await tester.pumpWidget(_wrap(HelpSupportScreen(controller: c)));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Contact Support'), findsOneWidget);
    expect(find.textContaining('3475952385'), findsNothing);
    expect(find.textContaining('+92'), findsNothing);
    await tester.scrollUntilVisible(
      find.text(GameData.developerCredit),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(GameData.developerCredit), findsOneWidget);
  });

  testWidgets('Settings shows Contact Support, toggles, and hides phone number', (tester) async {
    final c = await _makeController();
    await tester.pumpWidget(_wrap(SettingsScreen(controller: c)));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Contact Support'), findsOneWidget);
    expect(find.textContaining('3475952385'), findsNothing);
    expect(find.textContaining('+92'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  final screenSizes = <String, Size>{
    'small_320x640': const Size(320, 640),
    'standard_360x800': const Size(360, 800),
    'large_412x915': const Size(412, 915),
    'tablet_800x1280': const Size(800, 1280),
  };

  for (final entry in screenSizes.entries) {
    testWidgets('No layout overflow on ${entry.key} across main tabs & screens',
        (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final c = await _makeController();
      await tester.pumpWidget(_wrap(MainShell(controller: c)));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull, reason: 'Home on ${entry.key}');

      // Tap through bottom tabs
      for (final tabLabel in ['Map', 'Battle', 'Boxes', 'Profile']) {
        await tester.tap(find.text(tabLabel));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason: '$tabLabel on ${entry.key}',
        );
      }

      // Check secondary screens
      for (final screen in [
        TreasureHuntScreen(controller: c, zone: GameData.zones.first),
        MissionsScreen(controller: c),
        AchievementsScreen(controller: c),
        LeaderboardScreen(controller: c),
      ]) {
        await tester.pumpWidget(_wrap(screen));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason: '${screen.runtimeType} on ${entry.key}',
        );
      }
    });
  }
}
