import 'package:flutter/material.dart';

/// The East Africa University crest in a clean white circle.
/// Used on the Splash and Login screens so both look the same.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: colors.outlineVariant),
        // A very soft shadow lifts the crest off the warm page colour.
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.06),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/eau_logo.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          semanticLabel: 'East Africa University logo',
        ),
      ),
    );
  }
}
