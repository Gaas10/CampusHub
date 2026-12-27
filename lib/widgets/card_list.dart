import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A scrolling list of cards with the same margins on every screen.
class CardList extends StatelessWidget {
  const CardList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        // On the web the cards stay a comfortable width.
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          // 96 at the bottom, so the + button never covers the last card.
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.m,
            96,
          ),
          itemCount: itemCount,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.s),
          itemBuilder: itemBuilder,
        ),
      ),
    );
  }
}
