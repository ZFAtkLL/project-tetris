import 'package:flutter/material.dart';
import '../services/save_manager.dart';

enum SpeedPreset { slow, normal, fast }
enum AppTheme { classicDark, neonPurple, iceBlue, neonGlow }

class AppSettings extends ChangeNotifier {
  SpeedPreset speedPreset = SpeedPreset.normal;
  AppTheme theme = AppTheme.classicDark;
  bool soundEnabled = true;

  // Maps preset to drop interval in ms
  int get dropIntervalMs {
    switch (speedPreset) {
      case SpeedPreset.slow: return 1500;
      case SpeedPreset.normal: return 1000;
      case SpeedPreset.fast: return 600;
    }
  }

  ThemeData get themeData {
    switch (theme) {
      case AppTheme.classicDark:
        return _buildTheme(
          background: const Color(0xFF0A0A0A),
          surface: const Color(0xFF1A1A1A),
          primary: Colors.cyanAccent,
          accent: Colors.tealAccent,
        );
      case AppTheme.neonPurple:
        return _buildTheme(
          background: const Color(0xFF0D0010),
          surface: const Color(0xFF1A0030),
          primary: Colors.purpleAccent,
          accent: const Color(0xFFFF40FF),
        );
      case AppTheme.iceBlue:
        return _buildTheme(
          background: const Color(0xFF030D1A),
          surface: const Color(0xFF051D30),
          primary: const Color(0xFF00BFFF),
          accent: const Color(0xFF40E0FF),
        );
      case AppTheme.neonGlow:
        return _buildTheme(
          background: const Color(0xFF000000), // Pure black
          surface: const Color(0xFF0D0D0D),
          primary: const Color(0xFF00FFFF), // Neon Cyan
          accent: const Color(0xFFFF00FF), // Neon Magenta
        );
    }
  }

  ThemeData _buildTheme({
    required Color background,
    required Color surface,
    required Color primary,
    required Color accent,
  }) {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 4,
          color: primary,
        ),
        iconTheme: IconThemeData(color: primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: primary,
          side: BorderSide(color: primary.withValues(alpha: 0.4)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(primary),
        trackColor: WidgetStateProperty.all(primary.withValues(alpha: 0.4)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        thumbColor: primary,
      ),
    );
  }

  Future<void> load() async {
    final s = await SaveManager.loadSettings();
    final presetStr = s['speedPreset'] as String? ?? 'normal';
    final themeIdx = s['themeIndex'] as int? ?? 0;
    soundEnabled = s['soundEnabled'] as bool? ?? true;

    speedPreset = SpeedPreset.values.firstWhere(
      (e) => e.name == presetStr,
      orElse: () => SpeedPreset.normal,
    );
    theme = AppTheme.values[themeIdx.clamp(0, AppTheme.values.length - 1)];
    notifyListeners();
  }

  Future<void> save() async {
    await SaveManager.saveSettings(
      speedPreset: speedPreset.name,
      themeIndex: theme.index,
      soundEnabled: soundEnabled,
    );
    notifyListeners();
  }
}
