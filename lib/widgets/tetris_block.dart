import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';

class TetrisBlock extends StatelessWidget {
  final Color color;
  final double size;
  final bool isGhost;

  const TetrisBlock({
    super.key,
    required this.color,
    this.size = 20.0,
    this.isGhost = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AppSettings>().theme;
    final isNeonGlow = theme == AppTheme.neonGlow;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isGhost ? color.withValues(alpha: 0.2) : color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isNeonGlow 
              ? color.withValues(alpha: 0.8) 
              : Colors.white.withValues(alpha: 0.1),
          width: isNeonGlow ? 1.5 : 0.5,
        ),
        boxShadow: isGhost ? null : [
          if (isNeonGlow) ...[
            BoxShadow(
              color: color.withValues(alpha: 0.6),
              blurRadius: 8,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: -2,
            ),
          ] else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 2,
              offset: const Offset(1, 1),
            ),
        ],
      ),
    );
  }
}
