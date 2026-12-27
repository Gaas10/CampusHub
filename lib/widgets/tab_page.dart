import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The frame of a main tab: a large title at the top and the content below.
/// Main tabs have no app bar; [onAdd] adds the + button.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.title,
    required this.child,
    this.onAdd,
    this.addTooltip,
  });

  final String title;
  final Widget child;
  final VoidCallback? onAdd;
  final String? addTooltip;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.l,
                AppSpacing.m,
                0,
              ),
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
      floatingActionButton: onAdd == null
          ? null
          : FloatingActionButton(
              tooltip: addTooltip,
              onPressed: onAdd,
              child: const Icon(Icons.add),
            ),
    );
  }
}
