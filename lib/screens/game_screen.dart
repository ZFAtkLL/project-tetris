import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/game_controller.dart';
import '../widgets/board_widget.dart';
import '../widgets/previews.dart';
import '../services/save_manager.dart';

class GameScreen extends StatefulWidget {
  final GameController controller;
  final AppSettings appSettings;

  const GameScreen({super.key, required this.controller, required this.appSettings});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double _dragAccumX = 0;
  double _dragAccumY = 0;
  static const double _threshold = 28.0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    super.dispose();
  }

  void _onControllerChange() {
    if (widget.controller.status == GameStatus.gameOver) {
      SaveManager.clearSave();
      // Save score to leaderboard
      SaveManager.saveScore(widget.controller.score);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final gc = widget.controller;
          final primary = Theme.of(context).colorScheme.primary;

          return SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    // ── Top bar: score + pause
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Row(
                        children: [
                          // Score
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('SCORE', style: TextStyle(fontSize: 11, color: primary, letterSpacing: 2, fontWeight: FontWeight.bold)),
                              Text(
                                '${gc.score}',
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Hold preview (top right)
                          HoldSlot(heldPiece: gc.heldPiece, canHold: gc.canHold),
                          const SizedBox(width: 8),
                          // Next preview
                          NextPiecePreview(nextPiece: gc.nextPiece),
                          const SizedBox(width: 4),
                          // Pause
                          IconButton(
                            icon: Icon(gc.status == GameStatus.paused ? Icons.play_arrow_rounded : Icons.pause_rounded, color: primary),
                            onPressed: () {
                              if (gc.status == GameStatus.playing) {
                                gc.pauseGame();
                                _showPauseMenu();
                              } else if (gc.status == GameStatus.paused) {
                                _showPauseMenu();
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    // ── Board (fills all remaining space)
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Left side: Action button
                          Container(
                            width: 72,
                            alignment: Alignment.center,
                            child: _ActionButton(
                              primary: primary,
                              onTap: gc.rotate,
                              onLongPress: gc.hold,
                              canHold: gc.canHold,
                            ),
                          ),

                          // The board with swipe gestures
                          Expanded(
                            child: GestureDetector(
                              onHorizontalDragStart: (_) => _dragAccumX = 0,
                              onHorizontalDragUpdate: (d) {
                                _dragAccumX += d.delta.dx;
                                if (_dragAccumX > _threshold) {
                                  gc.moveRight();
                                  _dragAccumX -= _threshold;
                                } else if (_dragAccumX < -_threshold) {
                                  gc.moveLeft();
                                  _dragAccumX += _threshold;
                                }
                              },
                              onVerticalDragStart: (_) => _dragAccumY = 0,
                              onVerticalDragUpdate: (d) {
                                _dragAccumY += d.delta.dy;
                                if (_dragAccumY > _threshold) {
                                  gc.moveDown();
                                  _dragAccumY -= _threshold;
                                }
                              },
                              onDoubleTap: gc.hardDrop,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(0, 4, 4, 4),
                                child: BoardWidget(controller: gc),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ── Game Over overlay
                if (gc.status == GameStatus.gameOver)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.85),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'GAME OVER',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Theme.of(context).colorScheme.primary,
                              letterSpacing: 4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('${gc.score} pts', style: const TextStyle(fontSize: 28, color: Colors.white)),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: 200,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.refresh),
                              label: const Text('PLAY AGAIN', style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                              onPressed: gc.startGame,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            icon: const Icon(Icons.home_outlined, color: Colors.white54),
                            label: const Text('MAIN MENU', style: TextStyle(color: Colors.white54)),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showPauseMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                const Text('PAUSED', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 3)),
                const SizedBox(height: 24),
                _PauseRow(icon: Icons.play_arrow, label: 'RESUME', onTap: () { Navigator.pop(ctx); widget.controller.resumeGame(); }),
                const SizedBox(height: 12),
                _PauseRow(icon: Icons.refresh, label: 'RESTART', onTap: () { Navigator.pop(ctx); widget.controller.startGame(); }),
                const SizedBox(height: 12),
                _PauseRow(icon: Icons.settings, label: 'SETTINGS', onTap: () async {
                  await Navigator.pushNamed(context, '/settings');
                  // Re-apply speed after returning from settings
                  widget.controller.setSpeed(widget.appSettings.dropIntervalMs);
                }),
                const SizedBox(height: 12),
                _PauseRow(icon: Icons.exit_to_app, label: 'QUIT TO MENU', onTap: () async {
                  await SaveManager.saveGame(widget.controller);
                  if (mounted) { Navigator.pop(ctx); if (mounted) Navigator.pop(context); }
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final Color primary;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool canHold;

  const _ActionButton({
    required this.primary,
    required this.onTap,
    required this.onLongPress,
    required this.canHold,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: primary.withValues(alpha: 0.15),
          border: Border.all(color: primary.withValues(alpha: canHold ? 0.8 : 0.3), width: 2.5),
          boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.3), blurRadius: 16)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.rotate_right, color: primary.withValues(alpha: canHold ? 1.0 : 0.5), size: 22),
          ],
        ),
      ),
    );
  }
}

class _PauseRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PauseRow({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
        onPressed: onTap,
      ),
    );
  }
}
