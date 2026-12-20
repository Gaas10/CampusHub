import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A small rounded label such as "Student", "Quiz" or "Important".
///
/// It always holds words, never colour alone, so it is clear for everyone.
/// [strong] draws it dark, for labels that must stand out.
class ChipLabel extends StatelessWidget {
  const ChipLabel({
    super.key,
    required this.label,
    this.icon,
    this.strong = false,
  });

  final String label;
  final IconData? icon;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = strong ? colors.onPrimary : colors.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s + 4,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: ShapeDecoration(
        color: strong ? colors.primary : colors.surfaceContainerLow,
        shape: StadiumBorder(
          side: BorderSide(
            color: strong ? colors.primary : colors.outlineVariant,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
