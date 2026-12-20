import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import 'auth_gate.dart';

/// The first screen: the university crest while the app gets ready.
///
/// Firebase is already initialised in main.dart before this screen is drawn,
/// so here we only show the brand for a moment and then open the AuthGate,
/// which decides between Login and the shell for the user's role.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _showFor = Duration(milliseconds: 1800);

  @override
  void initState() {
    super.initState();
    Future.delayed(_showFor, _openAuthGate);
  }

  void _openAuthGate() {
    // The user may have left this screen already (e.g. hot restart).
    if (!mounted) return;
    // pushReplacement: Back must not return to the splash screen.
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const AuthGate()));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: _FadeIn(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLogo(size: 136),
                        const SizedBox(height: AppSpacing.l),
                        Text('CampusHub', style: textTheme.headlineLarge),
                        const SizedBox(height: AppSpacing.s),
                        Text(
                          'Everything on campus, in one place.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: Column(
                children: [
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    'East Africa University · Galkayo Campus',
                    textAlign: TextAlign.center,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fades and slightly lifts its child in when the screen opens.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
