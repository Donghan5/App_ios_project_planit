import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/utils/date_formatters.dart';
import '../../data/schedule_repository.dart';
import '../../domain/schedule_item.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ScheduleRepository(),
);

/// All items, earliest first. Reads them again after every change.
final scheduleListProvider =
    AsyncNotifierProvider<ScheduleListNotifier, List<ScheduleItem>>(
      ScheduleListNotifier.new,
    );

class ScheduleListNotifier extends AsyncNotifier<List<ScheduleItem>> {
  ScheduleRepository get _repo => ref.read(scheduleRepositoryProvider);

  @override
  Future<List<ScheduleItem>> build() => _repo.getAllItems();

  Future<void> addItem(ScheduleItem item) async {
    await _repo.insert(item);
    await _reload();
  }

  Future<void> updateItem(ScheduleItem item) async {
    await _repo.update(item);
    await _reload();
  }

  Future<void> toggleDone(ScheduleItem item) =>
      updateItem(item.copyWith(isCompleted: !item.isCompleted));

  Future<void> deleteItem(int id) async {
    // Dismissible requires that a swiped item leaves the list at once.
    state = state.whenData(
      (items) => items.where((item) => item.id != id).toList(),
    );
    await _repo.delete(id);
    await _reload();
  }

  Future<void> _reload() async {
    state = AsyncData(await _repo.getAllItems());
  }
}

/// The items of one day.
typedef ScheduleSection = ({String title, List<ScheduleItem> items});

/// The list split by day. Keeps the order of [scheduleListProvider].
final scheduleSectionsProvider = Provider<AsyncValue<List<ScheduleSection>>>(
  (ref) => ref.watch(scheduleListProvider).whenData((items) {
    final itemsByDay = <String, List<ScheduleItem>>{};
    for (final item in items) {
      final day = sectionFormatter.format(item.timestamp);
      itemsByDay.putIfAbsent(day, () => []).add(item);
    }
    return [
      for (final MapEntry(:key, :value) in itemsByDay.entries)
        (title: key, items: value),
    ];
  }),
);

/// One item, or null if it does not exist.
final scheduleItemProvider = Provider.family<AsyncValue<ScheduleItem?>, int>(
  (ref, id) => ref
      .watch(scheduleListProvider)
      .whenData((items) => items.where((item) => item.id == id).firstOrNull),
);
