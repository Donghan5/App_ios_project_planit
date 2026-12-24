import 'package:flutter/material.dart';

import '../../../../shared/utils/date_formatters.dart';

/// Two buttons that open the pickers for the day and the time of [value].
class DateTimeButtons extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  const DateTimeButtons({
    super.key,
    required this.value,
    required this.onChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('ko', 'KR'),
    );
    if (date == null || !context.mounted) return;
    onChanged(
      value.copyWith(year: date.year, month: date.month, day: date.day),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null || !context.mounted) return;
    onChanged(value.copyWith(hour: time.hour, minute: time.minute));
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDate(context),
            icon: const Icon(Icons.calendar_today),
            label: Text(sectionFormatter.format(value)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickTime(context),
            icon: const Icon(Icons.access_time),
            label: Text(timeFormatter.format(value)),
          ),
        ),
      ],
    );
  }
}
