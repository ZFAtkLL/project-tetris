import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/app_settings.dart';
import 'models/game_controller.dart';
import 'screens/menu_screen.dart';
import 'screens/game_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'services/save_manager.dart';
import 'services/sound_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TetrisApp());
}

class TetrisApp extends StatefulWidget {
  const TetrisApp({super.key});

  @override
  State<TetrisApp> createState() => _TetrisAppState();
}

class _TetrisAppState extends State<TetrisApp> {
  final AppSettings _appSettings = AppSettings();
  final GameController _controller = GameController();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _controller.onAutoSave = _autoSave;
    _appSettings.addListener(_onSettingsChange);
    _initSettings();
  }

  void _onSettingsChange() {
    _controller.setTheme(_appSettings.theme);
  }

  Future<void> _initSettings() async {
    await _appSettings.load();
    _controller.setSpeed(_appSettings.dropIntervalMs);
    _controller.setTheme(_appSettings.theme);
    SoundManager.isSoundEnabled = _appSettings.soundEnabled;
  }

  Future<void> _autoSave() async {
    if (_controller.status == GameStatus.playing ||
        _controller.status == GameStatus.paused) {
      await SaveManager.saveGame(_controller);
    } else if (_controller.status == GameStatus.gameOver) {
      await SaveManager.clearSave();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _appSettings,
      child: ListenableBuilder(
        listenable: _appSettings,
        builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'TETRIS',
            theme: _appSettings.themeData,
            initialRoute: '/',
            onGenerateRoute: (settings) {
              if (settings.name == '/') {
                return MaterialPageRoute(builder: (_) => const MenuScreen());
              }
              if (settings.name == '/leaderboard') {
                return MaterialPageRoute(builder: (_) => const LeaderboardScreen());
              }
              if (settings.name == '/settings') {
                return MaterialPageRoute(
                  builder: (_) => SettingsScreen(settings: _appSettings),
                );
              }
              if (settings.name == '/game') {
                final args = settings.arguments as Map<String, dynamic>? ?? {};
                if (args['mode'] == 'new') {
                  _controller.startGame();
                } else if (args['mode'] == 'continue') {
                  SaveManager.loadGame(_controller).then((_) {
                    if (_controller.status != GameStatus.playing) {
                      _controller.resumeGame();
                    }
                  });
                }
                return MaterialPageRoute(
                  builder: (_) => GameScreen(
                    controller: _controller,
                    appSettings: _appSettings,
                  ),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _appSettings.removeListener(_onSettingsChange);
    _controller.dispose();
    _appSettings.dispose();
    super.dispose();
  }
}
