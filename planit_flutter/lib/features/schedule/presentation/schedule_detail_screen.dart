import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/constants/strings.dart';
import '../../../shared/utils/date_formatters.dart';
import '../domain/schedule_item.dart';
import 'providers/schedule_providers.dart';

class ScheduleDetailScreen extends ConsumerWidget {
  final int itemId;

  const ScheduleDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.scheduleDetail),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => context.push('/form?id=$itemId'),
            child: const Text(Strings.editButton),
          ),
        ],
      ),
      body: ref
          .watch(scheduleItemProvider(itemId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data:
                (item) =>
                    item == null
                        ? const Center(child: Text(Strings.itemNotFound))
                        : _ItemDetails(item: item),
          ),
    );
  }
}

class _ItemDetails extends StatelessWidget {
  final ScheduleItem item;

  const _ItemDetails({required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final factStyle = textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final facts = [
      '${Strings.datePrefix}${detailFormatter.format(item.timestamp)}',
      '${Strings.durationLabel}: ${formatDuration(item.durationMinutes)}',
      '${Strings.endTimePrefix}${timeFormatter.format(item.endTime)}',
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            style: textTheme.headlineLarge?.copyWith(
              decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
          if (item.isCompleted)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Chip(
                label: const Text(Strings.completedBadge),
                avatar: const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: Colors.green,
                ),
                backgroundColor: Colors.green.withValues(alpha: 0.1),
              ),
            ),
          const SizedBox(height: 8),
          for (final fact in facts)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(fact, style: factStyle),
            ),
          if (item.descriptionText.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(item.descriptionText, style: textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}
