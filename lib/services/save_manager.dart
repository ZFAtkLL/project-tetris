import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_controller.dart';
import '../models/tetromino.dart';
import '../models/app_settings.dart';

class SaveManager {
  static const String _keyBoard = 'tetris_board';
  static const String _keyScore = 'tetris_score';
  static const String _keySettings = 'tetris_settings';
  static const String _keyLeaderboard = 'tetris_leaderboard';
  static const String _keyActiveState = 'tetris_active_state';
  static const String _keyNextPiece = 'tetris_next_piece';
  static const String _keyHeldPiece = 'tetris_held_piece';

  static Future<void> saveGame(GameController gc) async {
    final prefs = await SharedPreferences.getInstance();

    final boardData = gc.board.grid.map((row) =>
      row.map((type) => type?.name).toList()
    ).toList();

    await prefs.setString(_keyBoard, jsonEncode(boardData));
    await prefs.setInt(_keyScore, gc.score);

    // Save active state
    if (gc.activePiece != null) {
      await prefs.setString(_keyActiveState, jsonEncode({
        'type': gc.activePiece!.type.name,
        'rotation': gc.activePiece!.rotation,
        'x': gc.activeX,
        'y': gc.activeY,
        'canHold': gc.canHold,
        'linesCleared': gc.linesCleared,
      }));
    }

    // Save next piece
    if (gc.nextPiece != null) {
      await prefs.setString(_keyNextPiece, jsonEncode({
        'type': gc.nextPiece!.type.name,
        'rotation': gc.nextPiece!.rotation,
      }));
    }

    // Save held piece
    if (gc.heldPiece != null) {
      await prefs.setString(_keyHeldPiece, jsonEncode({
        'type': gc.heldPiece!.type.name,
        'rotation': gc.heldPiece!.rotation,
      }));
    } else {
      await prefs.remove(_keyHeldPiece);
    }
  }

  static Future<bool> hasSave() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyBoard);
  }

  static Future<void> loadGame(GameController gc) async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_keyBoard)) return;

    final boardString = prefs.getString(_keyBoard);
    if (boardString != null) {
      final List<dynamic> boardData = jsonDecode(boardString);
      gc.board.reset();
      for (int r = 0; r < boardData.length; r++) {
        for (int c = 0; c < boardData[r].length; c++) {
          final String? typeName = boardData[r][c];
          if (typeName != null) {
            gc.board.grid[r][c] = TetrominoType.values.firstWhere((e) => e.name == typeName);
          }
        }
      }
    }

    gc.score = prefs.getInt(_keyScore) ?? 0;

    // Load active state
    final activeString = prefs.getString(_keyActiveState);
    if (activeString != null) {
      final data = jsonDecode(activeString);
      final type = TetrominoType.values.firstWhere((e) => e.name == data['type']);
      gc.activePiece = Tetromino.create(type, rotation: data['rotation'], theme: gc.currentTheme);
      gc.activeX = data['x'];
      gc.activeY = data['y'];
      gc.canHold = data['canHold'] ?? true;
      gc.linesCleared = data['linesCleared'] ?? 0;
    }

    // Load next piece
    final nextString = prefs.getString(_keyNextPiece);
    if (nextString != null) {
      final data = jsonDecode(nextString);
      final type = TetrominoType.values.firstWhere((e) => e.name == data['type']);
      gc.nextPiece = Tetromino.create(type, rotation: data['rotation'], theme: gc.currentTheme);
    }

    // Load held piece
    final heldString = prefs.getString(_keyHeldPiece);
    if (heldString != null) {
      final data = jsonDecode(heldString);
      final type = TetrominoType.values.firstWhere((e) => e.name == data['type']);
      gc.heldPiece = Tetromino.create(type, rotation: data['rotation'], theme: gc.currentTheme);
    }

    gc.status = GameStatus.paused;
    gc.updateState(); // Helper to refresh ghostY etc.
  }

  static Future<void> clearSave() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBoard);
    await prefs.remove(_keyScore);
    await prefs.remove(_keyActiveState);
    await prefs.remove(_keyNextPiece);
    await prefs.remove(_keyHeldPiece);
  }

  // ── Settings ─────────────────────────────────────────

  static Future<void> saveSettings({
    required String speedPreset,
    required int themeIndex,
    required bool soundEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySettings, jsonEncode({
      'speedPreset': speedPreset,
      'themeIndex': themeIndex,
      'soundEnabled': soundEnabled,
    }));
  }

  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_keySettings);
    if (s != null) return jsonDecode(s);
    return {'speedPreset': 'normal', 'themeIndex': 0, 'soundEnabled': true};
  }

  // ── Leaderboard ───────────────────────────────────────

  static Future<void> saveScore(int score) async {
    final scores = await loadLeaderboard();
    scores.add(score);
    scores.sort((a, b) => b.compareTo(a));
    final top10 = scores.take(10).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLeaderboard, jsonEncode(top10));
  }

  static Future<List<int>> loadLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_keyLeaderboard);
    if (s == null) return [];
    final List<dynamic> raw = jsonDecode(s);
    return raw.map((e) => e as int).toList();
  }
}
