import '../models/board.dart';
import '../models/game_controller.dart';
import '../models/tetromino.dart';
import '../models/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BoardWidget extends StatelessWidget {
  final GameController controller;

  const BoardWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AppSettings>().theme;
    return AspectRatio(
      aspectRatio: Board.cols / Board.rows,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: Colors.white10, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: CustomPaint(
          painter: BoardPainter(
            controller: controller,
            theme: theme,
          ),
        ),
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  final GameController controller;
  final AppTheme theme;

  BoardPainter({required this.controller, required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final double blockWidth = size.width / Board.cols;
    final double blockHeight = size.height / Board.rows;

    // Draw grid lines
    final Paint gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= Board.cols; i++) {
      canvas.drawLine(Offset(i * blockWidth, 0), Offset(i * blockWidth, size.height), gridPaint);
    }
    for (int i = 0; i <= Board.rows; i++) {
      canvas.drawLine(Offset(0, i * blockHeight), Offset(size.width, i * blockHeight), gridPaint);
    }

    // Draw locked blocks
    for (int r = 0; r < Board.rows; r++) {
      for (int c = 0; c < Board.cols; c++) {
        final type = controller.board.grid[r][c];
        if (type != null) {
          final color = Tetromino.getColor(type, theme);
          _drawBlock(canvas, c, r, blockWidth, blockHeight, color, false, theme);
        }
      }
    }

    // Draw active piece
    final active = controller.activePiece;
    if (active != null) {
      // Ghost piece
      final ghostY = controller.board.ghostY(active, controller.activeX, controller.activeY);
      for (int r = 0; r < active.shape.length; r++) {
        for (int c = 0; c < active.shape[r].length; c++) {
          if (active.shape[r][c] != 0) {
            _drawBlock(canvas, controller.activeX + c, ghostY + r, blockWidth, blockHeight, active.color, true, theme);
          }
        }
      }

      // Actual piece
      for (int r = 0; r < active.shape.length; r++) {
        for (int c = 0; c < active.shape[r].length; c++) {
          if (active.shape[r][c] != 0) {
            _drawBlock(canvas, controller.activeX + c, controller.activeY + r, blockWidth, blockHeight, active.color, false, theme);
          }
        }
      }
    }
  }

  void _drawBlock(Canvas canvas, int x, int y, double width, double height, Color color, bool isGhost, AppTheme theme) {
    if (y < 0 || y >= Board.rows || x < 0 || x >= Board.cols) return;

    final rect = Rect.fromLTWH(x * width, y * height, width, height);
    final isNeonGlow = theme == AppTheme.neonGlow;

    if (isNeonGlow && !isGhost) {
      // Draw bloom/glow effect
      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(RRect.fromRectAndRadius(rect.inflate(4), const Radius.circular(6)), glowPaint);
      
      final glowPaint2 = Paint()
        ..color = color.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
      canvas.drawRRect(RRect.fromRectAndRadius(rect.inflate(8), const Radius.circular(10)), glowPaint2);
    }

    final paint = Paint()..color = isGhost ? color.withValues(alpha: 0.15) : color;
    final rrect = RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(4));
    
    canvas.drawRRect(rrect, paint);
    
    if (!isGhost) {
      // Border
      final borderPaint = Paint()
        ..color = isNeonGlow ? Colors.white.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isNeonGlow ? 1.5 : 0.5;
      canvas.drawRRect(rrect, borderPaint);

      if (isNeonGlow) {
        // Inner shine
        final shinePaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * width + 4, y * height + 4, 6, 2), const Radius.circular(1)), shinePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
