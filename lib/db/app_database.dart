import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/habit.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'habits.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            is_daily INTEGER NOT NULL,
            days_mask INTEGER NOT NULL,
            archived INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE completions(
            habit_id INTEGER NOT NULL,
            date TEXT NOT NULL,
            PRIMARY KEY (habit_id, date)
          )
        ''');
      },
    );
  }

  Future<List<Habit>> activeHabits() async {
    final db = await _database;
    final rows = await db.query('habits', where: 'archived = 0', orderBy: 'id ASC');
    return rows.map(Habit.fromMap).toList();
  }

  Future<void> addHabit(Habit habit) async {
    final db = await _database;
    await db.insert('habits', habit.toInsertMap());
  }

  Future<void> archiveHabit(int id) async {
    final db = await _database;
    await db.update('habits', {'archived': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<Set<int>> completedOn(String date) async {
    final db = await _database;
    final rows = await db.query('completions', where: 'date = ?', whereArgs: [date]);
    return rows.map((r) => r['habit_id'] as int).toSet();
  }

  Future<void> setDone(int habitId, String date, bool done) async {
    final db = await _database;
    if (done) {
      await db.insert(
        'completions',
        {'habit_id': habitId, 'date': date},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'completions',
        where: 'habit_id = ? AND date = ?',
        whereArgs: [habitId, date],
      );
    }
  }
}
