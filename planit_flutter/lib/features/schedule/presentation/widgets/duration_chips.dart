import 'package:flutter/material.dart';

import '../../../../shared/utils/date_formatters.dart';

class DurationChips extends StatelessWidget {
  static const _options = [30, 60, 90, 120];

  final int minutes;
  final ValueChanged<int> onChanged;

  const DurationChips({
    super.key,
    required this.minutes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final option in _options)
          ChoiceChip(
            label: Text(formatDuration(option)),
            selected: option == minutes,
            onSelected: (_) => onChanged(option),
          ),
      ],
    );
  }
}
