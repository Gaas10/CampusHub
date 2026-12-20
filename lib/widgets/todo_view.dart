import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'chip_label.dart';

/// The card every Part B starter screen shows until a student builds it.
///
/// A dashed border says "this is a placeholder", and the text tells the
/// student which task it is and which file to open.
class TodoView extends StatelessWidget {
  const TodoView({
    super.key,
    required this.task,
    required this.screen,
    required this.file,
    this.example,
  });

  /// The Part B task number, for example 1 for Courses.
  final int task;

  /// The screen's name, for example "Course list".
  final String screen;

  /// The file to open, for example "lib/screens/admin/course_list_screen.dart".
  final String file;

  /// A finished Part A file that shows how to build this one.
  final String? example;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final codeStyle = textTheme.bodyMedium?.copyWith(
      fontFamily: 'monospace',
      color: colors.secondary,
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CustomPaint(
            painter: _DashedCardPainter(
              border: colors.outline,
              fill: colors.surface,
              radius: AppRadius.card,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChipLabel(
                    label: 'Part B · Task $task',
                    icon: Icons.construction_rounded,
                    strong: true,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(screen, style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.s),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Open '),
                        TextSpan(text: file, style: codeStyle),
                        const TextSpan(text: ' and build this screen.'),
                      ],
                    ),
                    style: textTheme.bodyMedium,
                  ),
                  if (example != null) ...[
                    const SizedBox(height: AppSpacing.s),
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Example to follow: '),
                          TextSpan(text: example, style: codeStyle),
                        ],
                      ),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints a white rounded card with a dashed outline.
/// Flutter's borders are solid only, so the dashes are drawn piece by piece
/// along the outline.
class _DashedCardPainter extends CustomPainter {
  const _DashedCardPainter({
    required this.border,
    required this.fill,
    required this.radius,
  });

  final Color border;
  final Color fill;
  final double radius;

  static const _dash = 8.0;
  static const _gap = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final card = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(card, Paint()..color = fill);

    final pen = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()..addRRect(card);
    for (final segment in outline.computeMetrics()) {
      for (var start = 0.0; start < segment.length; start += _dash + _gap) {
        canvas.drawPath(segment.extractPath(start, start + _dash), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedCardPainter old) {
    return old.border != border || old.fill != fill || old.radius != radius;
  }
}
