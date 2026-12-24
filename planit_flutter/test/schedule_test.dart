import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:planit_flutter/app/router.dart';
import 'package:planit_flutter/features/schedule/data/schedule_dto.dart';
import 'package:planit_flutter/features/schedule/data/schedule_repository.dart';
import 'package:planit_flutter/features/schedule/domain/schedule_item.dart';
import 'package:planit_flutter/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:planit_flutter/main.dart';
import 'package:planit_flutter/shared/constants/strings.dart';
import 'package:planit_flutter/shared/utils/date_formatters.dart';

/// Keeps the items in memory, sorted like the database query.
class FakeRepository implements ScheduleRepository {
  final Map<int, ScheduleItem> items = {};

  FakeRepository(List<ScheduleItem> initial) {
    initial.forEach(insert);
  }

  @override
  Future<List<ScheduleItem>> getAllItems() async =>
      items.values.toList()..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  @override
  Future<ScheduleItem?> getById(int id) async => items[id];

  @override
  Future<int> insert(ScheduleItem item) async {
    final id = item.id ?? items.length + 1;
    items[id] = item.copyWith(id: id);
    return id;
  }

  @override
  Future<int> update(ScheduleItem item) async {
    items[item.id!] = item;
    return 1;
  }

  @override
  Future<int> delete(int id) async => items.remove(id) == null ? 0 : 1;
}

ScheduleItem item(String title, DateTime time, {bool done = false}) =>
    ScheduleItem(title: title, timestamp: time, isCompleted: done);

void main() {
  setUpAll(() => initializeDateFormatting('ko_KR'));

  Future<FakeRepository> openApp(
    WidgetTester tester,
    List<ScheduleItem> items,
  ) async {
    final repository = FakeRepository(items);
    router.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [scheduleRepositoryProvider.overrideWithValue(repository)],
        child: const PlanITApp(),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  group('formatting and storage', () {
    test('formats durations', () {
      expect(formatDuration(0), '0분');
      expect(formatDuration(30), '30분');
      expect(formatDuration(120), '2시간');
      expect(formatDuration(90), '1시간 30분');
    });

    test('stores times in UTC and reads them back', () {
      final original = item('a', DateTime(2030, 1, 2, 3), done: true);
      final map = ScheduleDto.toMap(original.copyWith(id: 7));
      expect(map['timestamp'], endsWith('Z'));
      final copy = ScheduleDto.fromMap(map);
      expect(copy.id, 7);
      expect(copy.timestamp, original.timestamp);
      expect(copy.isCompleted, isTrue);
    });
  });

  testWidgets('groups the items by day, earliest first', (tester) async {
    await openApp(tester, [
      item('later', DateTime(2030, 1, 2, 9)),
      item('second', DateTime(2030, 1, 1, 12)),
      item('first', DateTime(2030, 1, 1, 9)),
    ]);
    final tops =
        [
          '2030년 1월 1일 화요일',
          'first',
          'second',
          '2030년 1월 2일 수요일',
          'later',
        ].map((text) => tester.getTopLeft(find.text(text)).dy).toList();
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('adds an item, which needs a title', (tester) async {
    final repository = await openApp(tester, []);
    expect(find.text(Strings.emptyTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text(Strings.titleRequired), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, ' dentist ');
    await tester.tap(find.text('1시간 30분'));
    await tester.pump();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('dentist'), findsOneWidget);
    expect(repository.items.values.single.durationMinutes, 90);
  });

  testWidgets('editing keeps an item completed', (tester) async {
    final repository = await openApp(tester, [
      item('old', DateTime(2020), done: true),
    ]);
    await tester.tap(find.text('old'));
    await tester.pumpAndSettle();
    expect(find.text(Strings.completedBadge), findsOneWidget);

    await tester.tap(find.text(Strings.editButton));
    await tester.pumpAndSettle();
    expect(find.text(Strings.pastDateWarning), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'new');
    await tester.pump();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(repository.items.values.single.title, 'new');
    expect(repository.items.values.single.isCompleted, isTrue);
  });

  testWidgets('swipes toggle and delete, and can be undone', (tester) async {
    final repository = await openApp(tester, [item('a', DateTime(2030))]);
    bool isDone() => repository.items[1]!.isCompleted;

    await tester.drag(find.text('a'), const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(isDone(), isTrue);
    expect(find.text(Strings.undoDoneMessage), findsOneWidget);
    await tester.tap(find.text(Strings.undoButton));
    await tester.pumpAndSettle();
    expect(isDone(), isFalse);

    await tester.drag(find.text('a'), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(repository.items, isEmpty);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    await tester.tap(find.text(Strings.undoButton));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);
  });
}
