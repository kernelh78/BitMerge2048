import 'package:flutter/material.dart';
import '../theme/theme_notifier.dart';

/// "COMBO 5  ×3" — 콤보가 늘 때마다 톡 튀어나온다
class ComboLabel extends StatelessWidget {
  final int combo;
  final int multiplier;
  const ComboLabel({super.key, required this.combo, required this.multiplier});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeScope.of(context);
    final color = multiplier >= 3 ? theme.accentWarm : theme.accent;
    return TweenAnimationBuilder<double>(
      key: ValueKey(combo),
      tween: Tween(begin: 1.25, end: 1.0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (_, scale, child) => Transform.scale(
        scale: scale,
        alignment: Alignment.centerLeft,
        child: child,
      ),
      child: Text(
        multiplier > 1 ? 'COMBO $combo  ×$multiplier' : 'COMBO $combo',
        style: TextStyle(
          fontSize: 16.0 + multiplier,
          fontWeight: FontWeight.w900,
          color: color,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class UndoButton extends StatelessWidget {
  final int undosLeft;

  /// null이면 비활성 상태로 표시
  final VoidCallback? onTap;
  const UndoButton({super.key, required this.undosLeft, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeScope.of(context);
    final color = onTap == null ? theme.textMuted : theme.accentWarm;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Undo, $undosLeft left',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.undo_rounded, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                '$undosLeft',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
