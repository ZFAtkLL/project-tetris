import 'package:flutter/material.dart';
import 'dart:math';
import 'app_settings.dart';

enum TetrominoType { I, O, T, S, Z, J, L }

class Tetromino {
  final TetrominoType type;
  final int rotation;
  final List<List<int>> shape;
  final Color color;

  const Tetromino({
    required this.type,
    required this.rotation,
    required this.shape,
    required this.color,
  });

  factory Tetromino.create(TetrominoType type, {int rotation = 0, AppTheme theme = AppTheme.classicDark}) {
    final shape = _getShape(type, rotation);
    final color = getColor(type, theme);
    return Tetromino(
      type: type,
      rotation: rotation,
      shape: shape,
      color: color,
    );
  }

  static Tetromino random({AppTheme theme = AppTheme.classicDark}) {
    const types = TetrominoType.values;
    final type = types[Random().nextInt(types.length)];
    return Tetromino.create(type, theme: theme);
  }

  Tetromino rotate({AppTheme theme = AppTheme.classicDark}) {
    return Tetromino.create(type, rotation: (rotation + 1) % 4, theme: theme);
  }

  static List<List<int>> _getShape(TetrominoType type, int rotation) {
    List<List<int>> baseShape;
    switch (type) {
      case TetrominoType.I:
        baseShape = [
          [0, 0, 0, 0],
          [1, 1, 1, 1],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ];
        break;
      case TetrominoType.O:
        baseShape = [
          [1, 1],
          [1, 1],
        ];
        break;
      case TetrominoType.T:
        baseShape = [
          [0, 1, 0],
          [1, 1, 1],
          [0, 0, 0],
        ];
        break;
      case TetrominoType.S:
        baseShape = [
          [0, 1, 1],
          [1, 1, 0],
          [0, 0, 0],
        ];
        break;
      case TetrominoType.Z:
        baseShape = [
          [1, 1, 0],
          [0, 1, 1],
          [0, 0, 0],
        ];
        break;
      case TetrominoType.J:
        baseShape = [
          [1, 0, 0],
          [1, 1, 1],
          [0, 0, 0],
        ];
        break;
      case TetrominoType.L:
        baseShape = [
          [0, 0, 1],
          [1, 1, 1],
          [0, 0, 0],
        ];
        break;
    }

    // Apply rotation
    List<List<int>> result = baseShape;
    for (int i = 0; i < rotation; i++) {
      result = _rotateMatrix(result);
    }
    return result;
  }

  static List<List<int>> _rotateMatrix(List<List<int>> matrix) {
    int n = matrix.length;
    List<List<int>> rotated = List.generate(n, (_) => List.filled(n, 0));
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        rotated[c][n - 1 - r] = matrix[r][c];
      }
    }
    return rotated;
  }

  static Color getColor(TetrominoType type, AppTheme theme) {
    if (theme == AppTheme.neonGlow) {
      switch (type) {
        case TetrominoType.I: return const Color(0xFF00FFFF); // Cyan
        case TetrominoType.O: return const Color(0xFFFFFF00); // Yellow
        case TetrominoType.T: return const Color(0xFFFF00FF); // Magenta
        case TetrominoType.S: return const Color(0xFF00FF00); // Green
        case TetrominoType.Z: return const Color(0xFFFF0000); // Red
        case TetrominoType.J: return const Color(0xFF007FFF); // Azure
        case TetrominoType.L: return const Color(0xFFFF7F00); // Orange
      }
    }

    if (theme == AppTheme.neonPurple) {
      return Colors.purpleAccent;
    }

    if (theme == AppTheme.iceBlue) {
      return const Color(0xFF00BFFF);
    }

    switch (type) {
      case TetrominoType.I: return Colors.cyan;
      case TetrominoType.O: return Colors.yellow;
      case TetrominoType.T: return Colors.purple;
      case TetrominoType.S: return Colors.green;
      case TetrominoType.Z: return Colors.red;
      case TetrominoType.J: return Colors.blue;
      case TetrominoType.L: return Colors.orange;
    }
  }
}
