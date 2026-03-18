import 'dart:async';
import 'package:flutter/material.dart';
import 'board.dart';
import '../models/tetromino.dart';
import '../models/app_settings.dart';
import '../services/sound_manager.dart';

enum GameStatus { idle, playing, paused, gameOver }

class GameController extends ChangeNotifier {
  final Board board = Board();

  Tetromino? activePiece;
  int activeX = 0;
  int activeY = 0;

  Tetromino? nextPiece;
  Tetromino? heldPiece;
  bool canHold = true;

  int score = 0;
  int linesCleared = 0;

  GameStatus status = GameStatus.idle;
  Timer? _timer;
  int dropInterval = 1000; // ms

  // Callback for when the game state should be auto-saved
  VoidCallback? onAutoSave;

  AppTheme currentTheme = AppTheme.classicDark;

  int activeGhostY = 0;

  GameController() {
    _generateNextPiece();
  }

  void _updateGhostY() {
    if (activePiece != null) {
      activeGhostY = board.ghostY(activePiece!, activeX, activeY);
    }
  }

  void updateState() {
    _updateGhostY();
    notifyListeners();
  }

  void setTheme(AppTheme theme) {
    currentTheme = theme;
    // Update colors for pieces if they exist
    if (nextPiece != null) {
      nextPiece = Tetromino.create(nextPiece!.type, rotation: nextPiece!.rotation, theme: theme);
    }
    if (heldPiece != null) {
      heldPiece = Tetromino.create(heldPiece!.type, rotation: heldPiece!.rotation, theme: theme);
    }
    if (activePiece != null) {
      activePiece = Tetromino.create(activePiece!.type, rotation: activePiece!.rotation, theme: theme);
    }
    notifyListeners();
  }

  void _generateNextPiece() {
    nextPiece = Tetromino.random(theme: currentTheme);
  }

  void startGame() {
    board.reset();
    score = 0;
    linesCleared = 0;
    status = GameStatus.playing;
    heldPiece = null;
    canHold = true;
    _generateNextPiece();
    _spawnPiece();
    _startTimer();
    notifyListeners();
  }

  void _spawnPiece() {
    activePiece = nextPiece;
    _generateNextPiece();
    activeX = (Board.cols / 2).floor() - (activePiece!.shape[0].length / 2).floor();
    activeY = -1; // Start above the board

    // Check if the newly spawned piece collides at spawn position — game over
    if (!board.canPlace(activePiece!, activeX, 0)) {
      _gameOver();
      return;
    }
    activeY = 0;
    canHold = true;
    _updateGhostY();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: dropInterval), (timer) {
      if (status == GameStatus.playing) {
        moveDown();
      }
    });
  }

  void pauseGame() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
      _timer?.cancel();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (status == GameStatus.paused) {
      status = GameStatus.playing;
      _startTimer();
      notifyListeners();
    }
  }

  void _gameOver() {
    status = GameStatus.gameOver;
    _timer?.cancel();
    SoundManager.playGameOver();
    onAutoSave?.call();
    notifyListeners();
  }

  void moveLeft() {
    if (status != GameStatus.playing || activePiece == null) return;
    if (board.canPlace(activePiece!, activeX - 1, activeY)) {
      activeX--;
      _updateGhostY();
      SoundManager.playMove();
      notifyListeners();
    }
  }

  void moveRight() {
    if (status != GameStatus.playing || activePiece == null) return;
    if (board.canPlace(activePiece!, activeX + 1, activeY)) {
      activeX++;
      _updateGhostY();
      SoundManager.playMove();
      notifyListeners();
    }
  }

  void moveDown() {
    if (status != GameStatus.playing || activePiece == null) return;
    if (board.canPlace(activePiece!, activeX, activeY + 1)) {
      activeY++;
    } else {
      _lockPiece();
    }
    _updateGhostY();
    notifyListeners();
  }

  void hardDrop() {
    if (status != GameStatus.playing || activePiece == null) return;
    activeY = board.ghostY(activePiece!, activeX, activeY);
    _lockPiece();
    _updateGhostY(); // For the next piece
    notifyListeners();
  }

  void rotate() {
    if (status != GameStatus.playing || activePiece == null) return;
    final rotated = activePiece!.rotate();
    if (board.canPlace(rotated, activeX, activeY)) {
      activePiece = rotated;
    } else if (board.canPlace(rotated, activeX - 1, activeY)) {
      activeX--;
      activePiece = rotated;
    } else if (board.canPlace(rotated, activeX + 1, activeY)) {
      activeX++;
      activePiece = rotated;
    }
    _updateGhostY();
    SoundManager.playRotate();
    notifyListeners();
  }

  void hold() {
    if (status != GameStatus.playing || activePiece == null || !canHold) return;

    if (heldPiece == null) {
      heldPiece = Tetromino.create(activePiece!.type, theme: currentTheme);
      _spawnPiece();
    } else {
      final temp = heldPiece;
      heldPiece = Tetromino.create(activePiece!.type, theme: currentTheme);
      activePiece = temp;
      activeX = (Board.cols / 2).floor() - (activePiece!.shape[0].length / 2).floor();
      activeY = 0;
    }
    canHold = false;
    _updateGhostY();
    SoundManager.playHold();
    notifyListeners();
  }

  void _lockPiece() {
    board.lock(activePiece!, activeX, activeY);
    final cleared = board.clearLines();
    if (cleared > 0) {
      linesCleared += cleared;
      final bonuses = [0, 100, 300, 500, 800];
      score += bonuses[cleared.clamp(0, 4)];
      SoundManager.playLineClear();
    } else {
      SoundManager.playDrop();
    }
    // Auto-save after every piece lock
    onAutoSave?.call();
    _spawnPiece();
  }

  void setSpeed(int ms) {
    dropInterval = ms;
    if (status == GameStatus.playing) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
