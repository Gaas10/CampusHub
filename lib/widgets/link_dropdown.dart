import 'package:flutter/material.dart';

import 'state_views.dart';

/// A drop-down that links to another document, for example the class of a
/// course. It is filled live from [stream]; the user sees names, and
/// [onChanged] gives the chosen document's ID.
class LinkDropdown<T> extends StatelessWidget {
  const LinkDropdown({
    super.key,
    required this.label,
    required this.icon,
    required this.stream,
    required this.idOf,
    required this.nameOf,
    required this.value,
    required this.onChanged,
    required this.emptyHint,
  });

  final String label;
  final IconData icon;
  final Stream<List<T>> stream;
  final String Function(T item) idOf;
  final String Function(T item) nameOf;
  final String? value;
  final ValueChanged<String?> onChanged;

  /// Shown when there is nothing to choose yet.
  final String emptyHint;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            friendlyErrorMessage(snapshot.error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          );
        }
        if (!snapshot.hasData) return const LinearProgressIndicator();

        final items = snapshot.data!;
        // A drop-down may only show a value that is one of its items. If the
        // saved document was deleted, start empty and ask for a new one.
        final known = items.any((item) => idOf(item) == value);

        return DropdownButtonFormField<String>(
          initialValue: known ? value : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            helperText: items.isEmpty ? emptyHint : null,
            helperMaxLines: 2,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem(value: idOf(item), child: Text(nameOf(item))),
          ],
          onChanged: onChanged,
          validator: (id) =>
              id == null ? 'Choose a ${label.toLowerCase()}.' : null,
        );
      },
    );
  }
}
