import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'services/game_controller.dart';
import 'theme/nomzo_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF16092C),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final controller = GameController();
  await controller.init();

  runApp(NomzoApp(controller: controller));
}

class NomzoApp extends StatelessWidget {
  final GameController controller;
  const NomzoApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOMZO',
      debugShowCheckedModeBanner: false,
      theme: NomzoTheme.buildTheme(),
      home: SplashScreen(controller: controller),
    );
  }
}
