import 'package:flutter/material.dart';

import '../../../../shared/constants/strings.dart';
import '../../domain/schedule_item.dart';
import 'schedule_tile.dart';

/// Swipe right to toggle "done", swipe left to delete.
class SwipeableScheduleTile extends StatelessWidget {
  final ScheduleItem item;
  final VoidCallback onTap;
  final Future<void> Function() onToggleDone;
  final VoidCallback onDelete;

  const SwipeableScheduleTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onToggleDone,
    required this.onDelete,
  });

  Future<bool> _staysDismissed(DismissDirection direction) async {
    if (direction == DismissDirection.endToStart) return true;
    await onToggleDone();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(item.id),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: Colors.green,
        child: Row(
          children: [
            Icon(Icons.check, color: colorScheme.onPrimary),
            const SizedBox(width: 8),
            Text(
              Strings.markDoneLabel,
              style: TextStyle(color: colorScheme.onPrimary),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: colorScheme.error,
        child: Text(
          Strings.deleteLabel,
          style: TextStyle(color: colorScheme.onError),
        ),
      ),
      confirmDismiss: _staysDismissed,
      onDismissed: (_) => onDelete(),
      child: ScheduleTile(item: item, onTap: onTap),
    );
  }
}
