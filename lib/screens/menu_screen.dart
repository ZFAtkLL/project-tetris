import 'package:flutter/material.dart';
import '../services/save_manager.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with RouteAware {
  bool _hasSave = false;

  @override
  void initState() {
    super.initState();
    _checkSave();
  }

  // Refresh save state every time we come back to this screen
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkSave();
  }

  Future<void> _checkSave() async {
    final hasSave = await SaveManager.hasSave();
    if (mounted) setState(() => _hasSave = hasSave);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A1A), Color(0xFF000000)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'TETRIS',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 64),
            _MenuButton(
              label: 'NEW GAME',
              icon: Icons.play_arrow,
              onPressed: () => Navigator.pushNamed(context, '/game', arguments: {'mode': 'new'}),
            ),
            if (_hasSave) ...[
              const SizedBox(height: 16),
              _MenuButton(
                label: 'CONTINUE',
                icon: Icons.restore,
                onPressed: () => Navigator.pushNamed(context, '/game', arguments: {'mode': 'continue'}),
              ),
            ],
            const SizedBox(height: 16),
            _MenuButton(
              label: 'SETTINGS',
              icon: Icons.settings,
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              label: 'LEADERBOARD',
              icon: Icons.emoji_events,
              onPressed: () => Navigator.pushNamed(context, '/leaderboard'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _MenuButton({required this.label, required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white10,
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
