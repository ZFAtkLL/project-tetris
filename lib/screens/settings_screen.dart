import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/sound_manager.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;
  const SettingsScreen({super.key, required this.settings});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppSettings get s => widget.settings;

  Future<void> _save() async {
    await s.save();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Speed ──────────────────────────────────────────
          const _SectionHeader('GAME SPEED'),
          const SizedBox(height: 12),
          Row(
            children: SpeedPreset.values.map((preset) {
              final isSelected = s.speedPreset == preset;
              final labels = {SpeedPreset.slow: 'SLOW', SpeedPreset.normal: 'NORMAL', SpeedPreset.fast: 'FAST'};
              final icons = {SpeedPreset.slow: Icons.snooze, SpeedPreset.normal: Icons.speed, SpeedPreset.fast: Icons.bolt};
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () async {
                      setState(() => s.speedPreset = preset);
                      await _save();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.2) : Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? theme.colorScheme.primary : Colors.white24,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icons[preset]!, color: isSelected ? theme.colorScheme.primary : Colors.white54),
                          const SizedBox(height: 6),
                          Text(
                            labels[preset]!,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? theme.colorScheme.primary : Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 28),
          // ── Theme ──────────────────────────────────────────
          const _SectionHeader('THEME'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ThemeSwatch(
                label: 'CLASSIC',
                primary: Colors.cyanAccent,
                bg: const Color(0xFF0A0A0A),
                isSelected: s.theme == AppTheme.classicDark,
                onTap: () async {
                  setState(() => s.theme = AppTheme.classicDark);
                  await _save();
                },
              ),
              _ThemeSwatch(
                label: 'NEON',
                primary: Colors.purpleAccent,
                bg: const Color(0xFF0D0010),
                isSelected: s.theme == AppTheme.neonPurple,
                onTap: () async {
                  setState(() => s.theme = AppTheme.neonPurple);
                  await _save();
                },
              ),
              _ThemeSwatch(
                label: 'ICE',
                primary: const Color(0xFF00BFFF),
                bg: const Color(0xFF030D1A),
                isSelected: s.theme == AppTheme.iceBlue,
                onTap: () async {
                  setState(() => s.theme = AppTheme.iceBlue);
                  await _save();
                },
              ),
              _ThemeSwatch(
                label: 'GLOW',
                primary: const Color(0xFF00FFFF),
                bg: const Color(0xFF000000),
                isSelected: s.theme == AppTheme.neonGlow,
                onTap: () async {
                  setState(() => s.theme = AppTheme.neonGlow);
                  await _save();
                },
              ),
            ],
          ),

          const SizedBox(height: 28),
          // ── Sound ──────────────────────────────────────────
          const _SectionHeader('SOUND & HAPTICS'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Vibration & Sound'),
            subtitle: const Text('Haptic feedback on piece actions'),
            value: s.soundEnabled,
            onChanged: (val) async {
              setState(() {
                s.soundEnabled = val;
                SoundManager.isSoundEnabled = val;
              });
              await _save();
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 13,
        letterSpacing: 2,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  final String label;
  final Color primary;
  final Color bg;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeSwatch({
    required this.label,
    required this.primary,
    required this.bg,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 90,
        width: 100, // Fixed width for Wrap layout
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary : Colors.white24,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: primary.withValues(alpha: 0.4), blurRadius: 12)]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.6), blurRadius: 8)],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? primary : Colors.white38,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
