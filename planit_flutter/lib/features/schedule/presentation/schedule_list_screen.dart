import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/constants/strings.dart';
import '../domain/schedule_item.dart';
import 'providers/schedule_providers.dart';
import 'widgets/date_section_header.dart';
import 'widgets/empty_state_widget.dart';
import 'widgets/swipeable_schedule_tile.dart';

class ScheduleListScreen extends ConsumerWidget {
  const ScheduleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.scheduleList)),
      body: ref
          .watch(scheduleSectionsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data:
                (sections) =>
                    sections.isEmpty
                        ? const EmptyStateWidget()
                        : _SectionList(sections: sections),
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/form'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SectionList extends ConsumerWidget {
  final List<ScheduleSection> sections;

  const _SectionList({required this.sections});

  Future<void> _toggleDone(
    BuildContext context,
    ScheduleListNotifier notifier,
    ScheduleItem item,
  ) async {
    await notifier.toggleDone(item);
    if (!context.mounted) return;
    _showUndo(
      context,
      item.isCompleted ? Strings.undoNotDoneMessage : Strings.undoDoneMessage,
      () => notifier.updateItem(item),
    );
  }

  void _delete(
    BuildContext context,
    ScheduleListNotifier notifier,
    ScheduleItem item,
  ) {
    notifier.deleteItem(item.id!);
    _showUndo(context, Strings.undoDeleteMessage, () => notifier.addItem(item));
  }

  void _showUndo(BuildContext context, String message, VoidCallback onUndo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: Strings.undoButton, onPressed: onUndo),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(scheduleListProvider.notifier);

    return CustomScrollView(
      slivers: [
        for (final section in sections) ...[
          SliverToBoxAdapter(child: DateSectionHeader(title: section.title)),
          SliverList.builder(
            itemCount: section.items.length,
            itemBuilder: (_, index) {
              final item = section.items[index];
              return SwipeableScheduleTile(
                key: ValueKey(item.id),
                item: item,
                onTap: () => context.push('/detail/${item.id}'),
                onToggleDone: () => _toggleDone(context, notifier, item),
                onDelete: () => _delete(context, notifier, item),
              );
            },
          ),
        ],
      ],
    );
  }
}
