import 'package:campushub/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  // Tests run offline, so stop google_fonts from trying to download Inter.
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('AppTheme uses the course book colours', () {
    final theme = AppTheme.light;

    expect(theme.colorScheme.primary, AppColors.ink);
    expect(theme.colorScheme.secondary, AppColors.navy);
    expect(theme.scaffoldBackgroundColor, AppColors.page);
    expect(theme.colorScheme.outlineVariant, AppColors.line);
    expect(theme.useMaterial3, isTrue);
  });

  test('Cards are flat with a thin border and radius 20', () {
    final shape = AppTheme.light.cardTheme.shape as RoundedRectangleBorder;

    expect(AppTheme.light.cardTheme.elevation, 0);
    expect(shape.side.color, AppColors.line);
    expect(shape.borderRadius, BorderRadius.circular(20));
  });
}
