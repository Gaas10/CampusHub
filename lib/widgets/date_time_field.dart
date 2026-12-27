import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// A form field for a date and a time: tap it, pick the day, then the hour.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final FormFieldValidator<DateTime>? validator;

  Future<void> _pick(
    BuildContext context,
    FormFieldState<DateTime> field,
  ) async {
    final now = DateTime.now();
    final start = field.value ?? now;

    final date = await showDatePicker(
      context: context,
      initialDate: start,
      // No past dates, except the saved date of an item being edited.
      firstDate: start.isBefore(now) ? start : now,
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null || !context.mounted) return;

    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    field.didChange(picked);
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: value,
      validator: validator,
      builder: (field) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => _pick(context, field),
          child: InputDecorator(
            isEmpty: field.value == null,
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: const Icon(Icons.event_outlined),
              errorText: field.errorText,
            ),
            child: field.value == null
                ? null
                : Text(formatDateTime(field.value!)),
          ),
        ),
      ),
    );
  }
}
