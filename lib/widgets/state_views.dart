import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// The four states of every list: loading, error, empty and data.
// These three widgets draw the first three, so all screens look the same.

/// A spinner in the middle of the screen while the first data arrives.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// A clear message and a **Try again** button.
///
/// Give it the error from the snapshot (`snapshot.error`). Firebase errors
/// become sentences a student can act on; the technical text is shown small
/// underneath, so a missing-index link can be copied.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    // A StreamBuilder keeps errors to itself, so print it for the debug console.
    debugPrint('ErrorView: $error');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 40, color: colors.error),
              const SizedBox(height: AppSpacing.m),
              Text(
                friendlyErrorMessage(error),
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              if (error is FirebaseException) ...[
                const SizedBox(height: AppSpacing.s),
                SelectableText(
                  (error as FirebaseException).message ?? '',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Turns an error into a sentence a student can act on.
/// ErrorView uses it for lists; forms use it in their SnackBars.
String friendlyErrorMessage(Object? error) {
  if (error is UnimplementedError) {
    // A Part B repository method that is not written yet.
    return error.message ?? 'This part is not built yet.';
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'permission-denied' =>
        'You do not have permission for this. Check your role in the users '
            'collection and that the Firestore rules are published.',
      'unavailable' =>
        'Cannot reach the database. Check your internet connection.',
      'failed-precondition' =>
        'Firestore needs an index for this list. Open the link below or in '
            'the debug console, create the index, wait a few minutes, then '
            'try again.',
      _ => 'Something went wrong (${error.code}).',
    };
  }
  return 'Something went wrong. Please try again.';
}

/// Shown when a list has no items yet, with a hint about what to do.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: colors.onSurfaceVariant),
              const SizedBox(height: AppSpacing.m),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
