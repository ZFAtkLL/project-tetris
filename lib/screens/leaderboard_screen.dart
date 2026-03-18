import 'package:flutter/material.dart';
import '../services/save_manager.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<int> _scores = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final scores = await SaveManager.loadLeaderboard();
    setState(() {
      _scores = scores;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('LEADERBOARD')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _scores.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.emoji_events_outlined, size: 64, color: primary.withValues(alpha: 0.3)),
                      const SizedBox(height: 16),
                      const Text(
                        'No scores yet!\nPlay a game to set a record.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _scores.length,
                  itemBuilder: (context, index) {
                    final score = _scores[index];
                    final medal = index == 0 ? '🥇' : index == 1 ? '🥈' : index == 2 ? '🥉' : '  ${index + 1}.';
                    final isTop = index < 3;

                    return AnimatedContainer(
                      duration: Duration(milliseconds: 150 + index * 30),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: isTop
                            ? primary.withValues(alpha: 0.1)
                            : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isTop ? primary.withValues(alpha: 0.4) : Colors.white12,
                          width: isTop ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(medal, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 16),
                          Text(
                            '$score',
                            style: TextStyle(
                              fontSize: isTop ? 26 : 22,
                              fontWeight: FontWeight.bold,
                              color: isTop ? primary : Colors.white70,
                            ),
                          ),
                          const Spacer(),
                          const Text('pts', style: TextStyle(color: Colors.white38, fontSize: 14)),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
