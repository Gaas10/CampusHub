import 'package:flutter/material.dart';

/// Asks "Delete [what]?" and returns true only if the user taps **Delete**.
///
/// Use it before every delete:
///   if (await confirmDelete(context, 'this faculty')) { ... }
Future<bool> confirmDelete(BuildContext context, String what) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete $what?'),
      content: const Text('This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  // Tapping outside the dialog returns null: treat it as "no".
  return confirmed ?? false;
}
