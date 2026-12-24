import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/constants/strings.dart';
import '../domain/schedule_item.dart';
import 'providers/schedule_providers.dart';
import 'widgets/date_time_buttons.dart';
import 'widgets/duration_chips.dart';
import 'widgets/field_message.dart';

/// Adds a new item, or edits the one with [editingId].
class ScheduleFormScreen extends ConsumerStatefulWidget {
  final int? editingId;

  const ScheduleFormScreen({super.key, this.editingId});

  @override
  ConsumerState<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends ConsumerState<ScheduleFormScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  ScheduleItem _item = ScheduleItem(title: '', timestamp: _nextRoundHour());
  bool _isLoading = false;

  static DateTime _nextRoundHour() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }

  bool get _isEditing => widget.editingId != null;
  bool get _isTitleValid => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _loadItem(widget.editingId!);
  }

  Future<void> _loadItem(int id) async {
    _isLoading = true;
    final item = await ref.read(scheduleRepositoryProvider).getById(id);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (item == null) return;
      _item = item;
      _titleController.text = item.title;
      _descriptionController.text = item.descriptionText;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final item = _item.copyWith(
      title: _titleController.text.trim(),
      descriptionText: _descriptionController.text,
    );
    final notifier = ref.read(scheduleListProvider.notifier);
    await (_isEditing ? notifier.updateItem(item) : notifier.addItem(item));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? Strings.editSchedule : Strings.addSchedule),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.titleSmall;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: Strings.titleHint,
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (!_isTitleValid)
          FieldMessage(
            Strings.titleRequired,
            color: Theme.of(context).colorScheme.error,
          ),
        const SizedBox(height: 24),
        Text(Strings.dateLabel, style: labelStyle),
        const SizedBox(height: 8),
        DateTimeButtons(
          value: _item.timestamp,
          onChanged:
              (value) =>
                  setState(() => _item = _item.copyWith(timestamp: value)),
        ),
        if (_item.timestamp.isBefore(DateTime.now()))
          const FieldMessage(Strings.pastDateWarning, color: Colors.orange),
        const SizedBox(height: 24),
        Text(Strings.durationLabel, style: labelStyle),
        const SizedBox(height: 8),
        DurationChips(
          minutes: _item.durationMinutes,
          onChanged:
              (value) => setState(
                () => _item = _item.copyWith(durationMinutes: value),
              ),
        ),
        const SizedBox(height: 24),
        Text(Strings.descriptionHeader, style: labelStyle),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLines: 5,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: _isTitleValid ? _save : null,
          child: Text(_isEditing ? Strings.submitEdit : Strings.submitAdd),
        ),
      ],
    );
  }
}
