import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../db/app_database.dart';
import '../models/habit.dart';
import '../utils.dart';
import 'add_habit_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with WidgetsBindingObserver {
  final _db = AppDatabase.instance;
  DateTime _day = DateTime.now();
  List<Habit> _habits = [];
  Set<int> _done = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final habits = await _db.activeHabits();
    final done = await _db.completedOn(dateKey(now));
    if (!mounted) return;
    setState(() {
      _day = now;
      _habits = habits;
      _done = done;
      _loading = false;
    });
  }

  Future<void> _toggle(Habit h, bool value) async {
    setState(() {
      if (value) {
        _done.add(h.id!);
      } else {
        _done.remove(h.id!);
      }
    });
    await _db.setDone(h.id!, dateKey(_day), value);
  }

  Future<void> _openAdd() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddHabitScreen()),
    );
    if (added == true) await _load();
  }

  Future<void> _confirmArchive(Habit h) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive this habit?'),
        content: Text(h.name, textDirection: textDirectionOf(h.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _db.archiveHabit(h.id!);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final daily = _habits.where((h) => h.daily).toList();
    final specific =
        _habits.where((h) => !h.daily && h.isDueOn(_day)).toList();
    final due = [...daily, ...specific];
    final doneCount = due.where((h) => _done.contains(h.id)).length;

    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_habits.isEmpty) {
      body = _emptyState(context);
    } else {
      body = ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          _progressCard(context, doneCount, due.length),
          if (due.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Nothing is scheduled for today.'),
            ),
          if (daily.isNotEmpty) ..._section(context, 'Daily habits', daily),
          if (specific.isNotEmpty)
            ..._section(context, 'Specific days', specific),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(DateFormat('EEEE, d MMMM').format(_day))),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add habit'),
      ),
    );
  }

  Widget _progressCard(BuildContext context, int done, int total) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$done of $total done today',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total == 0 ? 0.0 : done / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(BuildContext context, String title, List<Habit> list) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ),
      ...list.map(_tile),
    ];
  }

  Widget _tile(Habit h) {
    final done = _done.contains(h.id);
    return ListTile(
      leading: Checkbox(
        value: done,
        onChanged: (v) => _toggle(h, v ?? false),
      ),
      title: Text(
        h.name,
        textDirection: textDirectionOf(h.name),
        style: done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: h.daily ? null : Text(h.daysLabel),
      onTap: () => _toggle(h, !done),
      onLongPress: () => _confirmArchive(h),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.checklist, size: 64),
            const SizedBox(height: 16),
            Text('No habits yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Tap "Add habit" to create your first one.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
