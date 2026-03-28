// ============================================================
// ЗАВДАННЯ 2 — SQLite CRUD (sqflite)
// ============================================================
// Пакети:
//   sqflite: ^2.3.2
//   sqflite_common_ffi: ^2.3.3   ← для Windows/Linux desktop
//   path: ^1.9.0
//
// Таблиця tasks:
//   id        INTEGER PRIMARY KEY AUTOINCREMENT
//   title     TEXT
//   isDone    INTEGER  (0 = не виконано, 1 = виконано)
//   createdAt TEXT     (ISO 8601)

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

class TaskDatabase {
  // Singleton — одна інстанція на весь додаток
  static final TaskDatabase _instance = TaskDatabase._internal();
  factory TaskDatabase() => _instance;
  TaskDatabase._internal();

  Database? _db;

  // ── Ініціалізація ─────────────────────────────────────────

  /// Відкриває базу і створює таблицю tasks якщо її ще нема.
  /// Автоматично вмикає sqflite_ffi на Windows/Linux desktop.
  Future<void> initDb() async {
    // На Windows/Linux desktop sqflite потребує ffi-ініціалізації
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final fullPath = join(dbPath, 'tasks.db');

    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        // Створюємо таблицю за умовою завдання
        await db.execute('''
          CREATE TABLE tasks (
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            title     TEXT    NOT NULL,
            isDone    INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT    NOT NULL
          )
        ''');
      },
    );
  }

  /// Захист: кидає виняток якщо initDb() ще не викликали
  Database get _database {
    if (_db == null) {
      throw StateError('База не ініціалізована. Викличте initDb() спочатку.');
    }
    return _db!;
  }

  // ── CRUD ─────────────────────────────────────────────────

  /// Додає нову задачу (isDone = 0, createdAt = поточний час)
  /// Повертає id нового запису
  Future<int> addTask(String title) async {
    return await _database.insert('tasks', {
      'title': title,
      'isDone': 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// Повертає всі задачі від найновішої до найстарішої
  Future<List<Map<String, dynamic>>> getAllTasks() async {
    return await _database.query(
      'tasks',
      orderBy: 'createdAt DESC',
    );
  }

  /// Змінює статус: true → виконано (1), false → не виконано (0)
  Future<void> toggleTask(int id, bool isDone) async {
    await _database.update(
      'tasks',
      {'isDone': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Видаляє задачу за id
  Future<void> deleteTask(int id) async {
    await _database.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Повертає лише невиконані задачі (isDone = 0)
  Future<List<Map<String, dynamic>>> getActiveTasks() async {
    return await _database.query(
      'tasks',
      where: 'isDone = ?',
      whereArgs: [0],
      orderBy: 'createdAt DESC',
    );
  }

  /// Закриває з'єднання
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
