import 'tetromino.dart';

class Board {
  static const int rows = 20;
  static const int cols = 10;

  final List<List<TetrominoType?>> _grid = List.generate(
    rows,
    (_) => List.filled(cols, null),
  );

  List<List<TetrominoType?>> get grid => _grid;

  bool canPlace(Tetromino tetromino, int x, int y) {
    for (int r = 0; r < tetromino.shape.length; r++) {
      for (int c = 0; c < tetromino.shape[r].length; c++) {
        if (tetromino.shape[r][c] != 0) {
          int boardX = x + c;
          int boardY = y + r;

          if (boardX < 0 || boardX >= cols || boardY >= rows) {
            return false;
          }

          if (boardY >= 0 && _grid[boardY][boardX] != null) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void lock(Tetromino tetromino, int x, int y) {
    for (int r = 0; r < tetromino.shape.length; r++) {
      for (int c = 0; c < tetromino.shape[r].length; c++) {
        if (tetromino.shape[r][c] != 0) {
          int boardX = x + c;
          int boardY = y + r;

          if (boardY >= 0 && boardY < rows && boardX >= 0 && boardX < cols) {
            _grid[boardY][boardX] = tetromino.type;
          }
        }
      }
    }
  }

  int clearLines() {
    int linesCleared = 0;
    for (int r = rows - 1; r >= 0; r--) {
      bool isFull = true;
      for (int c = 0; c < cols; c++) {
        if (_grid[r][c] == null) {
          isFull = false;
          break;
        }
      }

      if (isFull) {
        _grid.removeAt(r);
        _grid.insert(0, List.filled(cols, null));
        linesCleared++;
        r++; // Check the same row index again
      }
    }
    return linesCleared;
  }

  void reset() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        _grid[r][c] = null;
      }
    }
  }

  int ghostY(Tetromino tetromino, int x, int y) {
    int currentY = y;
    while (canPlace(tetromino, x, currentY + 1)) {
      currentY++;
    }
    return currentY;
  }
}
