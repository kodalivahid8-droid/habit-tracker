import 'package:flutter/material.dart';

import '../db/app_database.dart';
import '../models/habit.dart';
import '../utils.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameCtrl = TextEditingController();
  bool _daily = true;
  int _mask = 0;
  TextDirection _dir = TextDirection.ltr;
  String? _nameError;
  String? _daysError;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() {
      final d = textDirectionOf(_nameCtrl.text);
      if (d != _dir) setState(() => _dir = d);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    String? nameError;
    String? daysError;
    if (name.isEmpty) nameError = 'Enter a habit name';
    if (!_daily && _mask == 0) daysError = 'Pick at least one day';
    if (nameError != null || daysError != null) {
      setState(() {
        _nameError = nameError;
        _daysError = daysError;
      });
      return;
    }
    await AppDatabase.instance.addHabit(
      Habit(name: name, daily: _daily, daysMask: _daily ? 0 : _mask),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New habit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            textDirection: _dir,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'English, മലയാളം or العربية',
              border: const OutlineInputBorder(),
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 24),
          Text('Repeat', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Every day'),
                icon: Icon(Icons.today),
              ),
              ButtonSegment(
                value: false,
                label: Text('Specific days'),
                icon: Icon(Icons.calendar_month),
              ),
            ],
            selected: {_daily},
            onSelectionChanged: (s) => setState(() {
              _daily = s.first;
              _daysError = null;
            }),
          ),
          if (!_daily) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < 7; i++)
                  FilterChip(
                    label: Text(weekdayShort[i]),
                    selected: (_mask & (1 << i)) != 0,
                    onSelected: (on) => setState(() {
                      _mask = on ? (_mask | (1 << i)) : (_mask & ~(1 << i));
                      _daysError = null;
                    }),
                  ),
              ],
            ),
            if (_daysError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _daysError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('Save habit'),
          ),
        ],
      ),
    );
  }
}
