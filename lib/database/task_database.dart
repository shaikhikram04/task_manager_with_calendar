import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/task_model.dart';

class TaskDatabase {
  static final TaskDatabase _instance = TaskDatabase._();
  static Database? _database;

  TaskDatabase._();

  factory TaskDatabase() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = join(await getDatabasesPath(), 'task_db.db');
    _database = await openDatabase(
      path,
      version: 2, // Increment version to trigger update
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
    return _database!;
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Drop the old table and create a new one
    await db.execute('DROP TABLE IF EXISTS tasks');
    await _createDB(db, newVersion);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        priority TEXT NOT NULL,
        hasReminder INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', {
      'title': task.title,
      'description': task.description,
      'date': task.date.toIso8601String(),
      'time': '${task.time.hour}:${task.time.minute}',
      'priority': task.priority.toString().split('.').last,
      'hasReminder': task.hasReminder ? 1 : 0,
      'createdAt': task.createdAt.toIso8601String(),
      'isCompleted': task.isCompleted ? 1 : 0,
    });
  }

  Future<List<Task>> getTasksByDate(DateTime date) async {
    final db = await database;
    final dateStr = DateTime(date.year, date.month, date.day).toIso8601String().split('T')[0];

    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: "date LIKE ?",
      whereArgs: ['$dateStr%'],
    );

    return List.generate(maps.length, (i) {
      final timeStr = maps[i]['time'].toString().split(':');
      return Task(
        title: maps[i]['title'],
        description: maps[i]['description'],
        date: DateTime.parse(maps[i]['date']),
        time: TimeOfDay(hour: int.parse(timeStr[0]), minute: int.parse(timeStr[1])),
        priority: TaskPriority.values.firstWhere(
          (e) => e.toString().split('.').last == maps[i]['priority'],
          orElse: () => TaskPriority.medium,
        ),
        hasReminder: maps[i]['hasReminder'] == 1,
        createdAt: DateTime.parse(maps[i]['createdAt']),
        isCompleted: maps[i]['isCompleted'] == 1,
      );
    });
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      'tasks',
      {
        'title': task.title,
        'description': task.description,
        'date': task.date.toIso8601String(),
        'time': '${task.time.hour}:${task.time.minute}',
        'priority': task.priority.toString().split('.').last,
        'hasReminder': task.hasReminder ? 1 : 0,
        'isCompleted': task.isCompleted ? 1 : 0,
      },
      where: 'createdAt = ?',
      whereArgs: [task.createdAt.toIso8601String()],
    );
  }

  Future<int> deleteTask(DateTime createdAt) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'createdAt = ?',
      whereArgs: [createdAt.toIso8601String()],
    );
  }
}
