import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/tetromino.dart';
import '../models/app_settings.dart';

class NextPiecePreview extends StatelessWidget {
  final Tetromino? nextPiece;

  const NextPiecePreview({super.key, required this.nextPiece});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('NEXT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(4),
          ),
          child: nextPiece == null
              ? null
              : CustomPaint(
                  painter: SmallPiecePainter(
                    piece: nextPiece!,
                    theme: context.watch<AppSettings>().theme,
                  ),
                ),
        ),
      ],
    );
  }
}

class HoldSlot extends StatelessWidget {
  final Tetromino? heldPiece;
  final bool canHold;

  const HoldSlot({super.key, required this.heldPiece, required this.canHold});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('HOLD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(4),
          ),
          child: heldPiece == null
              ? null
              : Opacity(
                  opacity: canHold ? 1.0 : 0.4,
                  child: CustomPaint(
                    painter: SmallPiecePainter(
                      piece: heldPiece!,
                      theme: context.watch<AppSettings>().theme,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class SmallPiecePainter extends CustomPainter {
  final Tetromino piece;
  final AppTheme theme;

  SmallPiecePainter({required this.piece, required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final double blockSize = size.width / 4;
    final double offsetX = (size.width - piece.shape[0].length * blockSize) / 2;
    final double offsetY = (size.height - piece.shape.length * blockSize) / 2;

    for (int r = 0; r < piece.shape.length; r++) {
      for (int c = 0; c < piece.shape[r].length; c++) {
        if (piece.shape[r][c] != 0) {
          final rect = Rect.fromLTWH(
            offsetX + c * blockSize,
            offsetY + r * blockSize,
            blockSize,
            blockSize,
          );
          _drawBlock(canvas, rect, piece.color, theme);
        }
      }
    }
  }

  void _drawBlock(Canvas canvas, Rect rect, Color color, AppTheme theme) {
    final isNeonGlow = theme == AppTheme.neonGlow;

    if (isNeonGlow) {
      // Glow
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawRRect(RRect.fromRectAndRadius(rect.inflate(2), const Radius.circular(4)), glowPaint);
    }

    final paint = Paint()..color = color;
    final rrect = RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(2));
    canvas.drawRRect(rrect, paint);

    if (isNeonGlow) {
      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawRRect(rrect, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
