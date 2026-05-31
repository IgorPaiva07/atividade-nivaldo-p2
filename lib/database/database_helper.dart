// lib/database/database_helper.dart
//
// Estratégia multiplataforma:
//   • Android / iOS / Windows / Linux / macOS  →  SQLite (sqflite)
//   • Flutter Web                              →  SharedPreferences (JSON)

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // ── SQLite (mobile / desktop) ──────────────────────────
  static Database? _db;
  static const _table = 'tasks';

  Future<Database> get _database async {
    if (_db != null) return _db!;

    // Windows / Linux / macOS precisam do FFI
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final path = join(await getDatabasesPath(), 'todo_app_v2.db');
    _db = await openDatabase(path, version: 1, onCreate: _onCreate);
    return _db!;
  }

  Future<void> _onCreate(Database db, int _) async {
    await db.execute('''
      CREATE TABLE $_table (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        title       TEXT    NOT NULL,
        description TEXT    DEFAULT '',
        isCompleted INTEGER NOT NULL DEFAULT 0,
        priority    TEXT    NOT NULL DEFAULT 'media',
        category    TEXT    NOT NULL DEFAULT 'Geral',
        createdAt   TEXT    NOT NULL,
        dueDate     TEXT,
        completedAt TEXT
      )
    ''');
    await _insertSamples(db);
  }

  Future<void> _insertSamples(Database db) async {
    final now = DateTime.now();
    final samples = [
      {'title': 'Estudar Flutter', 'description': 'Revisar widgets e estado', 'isCompleted': 0, 'priority': 'alta', 'category': 'Estudos', 'createdAt': now.subtract(const Duration(days: 2)).toIso8601String(), 'dueDate': now.add(const Duration(days: 3)).toIso8601String(), 'completedAt': null},
      {'title': 'Implementar SQLite', 'description': 'CRUD completo com sqflite', 'isCompleted': 1, 'priority': 'alta', 'category': 'Estudos', 'createdAt': now.subtract(const Duration(days: 5)).toIso8601String(), 'dueDate': null, 'completedAt': now.subtract(const Duration(days: 3)).toIso8601String()},
      {'title': 'Fazer compras', 'description': 'Arroz, feijão, frutas', 'isCompleted': 0, 'priority': 'media', 'category': 'Pessoal', 'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(), 'dueDate': now.add(const Duration(days: 1)).toIso8601String(), 'completedAt': null},
      {'title': 'Reunião de equipe', 'description': 'Sprint planning semanal', 'isCompleted': 1, 'priority': 'alta', 'category': 'Trabalho', 'createdAt': now.subtract(const Duration(days: 6)).toIso8601String(), 'dueDate': null, 'completedAt': now.subtract(const Duration(days: 5)).toIso8601String()},
      {'title': 'Academia', 'description': 'Treino de musculação', 'isCompleted': 1, 'priority': 'media', 'category': 'Saúde', 'createdAt': now.subtract(const Duration(days: 4)).toIso8601String(), 'dueDate': null, 'completedAt': now.subtract(const Duration(days: 4)).toIso8601String()},
      {'title': 'Pagar contas', 'description': 'Luz, água, internet', 'isCompleted': 0, 'priority': 'alta', 'category': 'Finanças', 'createdAt': now.toIso8601String(), 'dueDate': now.add(const Duration(days: 2)).toIso8601String(), 'completedAt': null},
    ];
    for (final t in samples) {
      await db.insert(_table, t);
    }
  }

  // ── Web helpers (SharedPreferences) ───────────────────
  static const _prefKey = 'tasks_json';
  static int _nextId = 1;

  Future<List<Task>> _webLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null) {
      // Primeira vez: carrega amostras
      final samples = _buildSamples();
      await _webSave(samples);
      return samples;
    }
    final list = (jsonDecode(raw) as List)
        .map((m) => Task.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    if (list.isNotEmpty) {
      _nextId = list.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }
    return list;
  }

  Future<void> _webSave(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(tasks.map((t) => t.toMap()).toList()));
  }

  List<Task> _buildSamples() {
    final now = DateTime.now();
    int id = 1;
    return [
      Task(id: id++, title: 'Estudar Flutter', description: 'Revisar widgets e estado', priority: 'alta', category: 'Estudos', createdAt: now.subtract(const Duration(days: 2)), dueDate: now.add(const Duration(days: 3))),
      Task(id: id++, title: 'Implementar banco', description: 'CRUD completo', isCompleted: true, priority: 'alta', category: 'Estudos', createdAt: now.subtract(const Duration(days: 5)), completedAt: now.subtract(const Duration(days: 3))),
      Task(id: id++, title: 'Fazer compras', description: 'Arroz, feijão, frutas', priority: 'media', category: 'Pessoal', createdAt: now.subtract(const Duration(days: 1)), dueDate: now.add(const Duration(days: 1))),
      Task(id: id++, title: 'Reunião de equipe', description: 'Sprint planning', isCompleted: true, priority: 'alta', category: 'Trabalho', createdAt: now.subtract(const Duration(days: 6)), completedAt: now.subtract(const Duration(days: 5))),
      Task(id: id++, title: 'Pagar contas', description: 'Luz, água, internet', priority: 'alta', category: 'Finanças', createdAt: now, dueDate: now.add(const Duration(days: 2))),
    ];
  }

  // ═══════════════════════════════════════════════════════
  //  API pública — mesma interface para Web e Nativo
  // ═══════════════════════════════════════════════════════

  // ── CREATE ──────────────────────────────────────────────
  Future<int> insertTask(Task task) async {
    if (kIsWeb) {
      final tasks = await _webLoad();
      final newTask = task.copyWith(id: _nextId++);
      tasks.insert(0, newTask);
      await _webSave(tasks);
      return newTask.id!;
    }
    final db = await _database;
    return db.insert(_table, task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ── READ ────────────────────────────────────────────────
  Future<List<Task>> getAllTasks() async {
    if (kIsWeb) {
      final tasks = await _webLoad();
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    }
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'createdAt DESC');
    return rows.map(Task.fromMap).toList();
  }

  Future<Map<String, int>> getStats() async {
    final tasks = await getAllTasks();
    final total = tasks.length;
    final done = tasks.where((t) => t.isCompleted).length;
    final now = DateTime.now();
    final overdue = tasks.where((t) =>
        !t.isCompleted && t.dueDate != null && t.dueDate!.isBefore(now)).length;
    return {
      'total': total,
      'completed': done,
      'pending': total - done,
      'overdue': overdue,
    };
  }

  Future<List<Map<String, dynamic>>> getCompletedByDay(int days) async {
    final tasks = await getAllTasks();
    final now = DateTime.now();
    final Map<String, int> counts = {};
    for (var i = days - 1; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      counts['${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}'] = 0;
    }
    for (final t in tasks) {
      if (t.isCompleted && t.completedAt != null) {
        final d = t.completedAt!;
        final key = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
        if (counts.containsKey(key)) counts[key] = counts[key]! + 1;
      }
    }
    return counts.entries.map((e) => {'day': e.key, 'count': e.value}).toList();
  }

  Future<List<Map<String, dynamic>>> getByCategory() async {
    final tasks = await getAllTasks();
    final Map<String, Map<String, int>> map = {};
    for (final t in tasks) {
      map.putIfAbsent(t.category, () => {'total': 0, 'done': 0});
      map[t.category]!['total'] = map[t.category]!['total']! + 1;
      if (t.isCompleted) map[t.category]!['done'] = map[t.category]!['done']! + 1;
    }
    return map.entries
        .map((e) => {'category': e.key, 'total': e.value['total'], 'done': e.value['done']})
        .toList()
      ..sort((a, b) => (b['total'] as int).compareTo(a['total'] as int));
  }

  // ── UPDATE ──────────────────────────────────────────────
  Future<void> updateTask(Task task) async {
    if (kIsWeb) {
      final tasks = await _webLoad();
      final i = tasks.indexWhere((t) => t.id == task.id);
      if (i != -1) { tasks[i] = task; await _webSave(tasks); }
      return;
    }
    final db = await _database;
    await db.update(_table, task.toMap(), where: 'id=?', whereArgs: [task.id]);
  }

  Future<void> toggleTask(int id, bool done) async {
    if (kIsWeb) {
      final tasks = await _webLoad();
      final i = tasks.indexWhere((t) => t.id == id);
      if (i != -1) {
        tasks[i] = tasks[i].copyWith(
          isCompleted: done,
          completedAt: done ? DateTime.now() : null,
        );
        await _webSave(tasks);
      }
      return;
    }
    final db = await _database;
    await db.update(_table, {
      'isCompleted': done ? 1 : 0,
      'completedAt': done ? DateTime.now().toIso8601String() : null,
    }, where: 'id=?', whereArgs: [id]);
  }

  // ── DELETE ──────────────────────────────────────────────
  Future<void> deleteTask(int id) async {
    if (kIsWeb) {
      final tasks = await _webLoad();
      tasks.removeWhere((t) => t.id == id);
      await _webSave(tasks);
      return;
    }
    final db = await _database;
    await db.delete(_table, where: 'id=?', whereArgs: [id]);
  }

  Future<void> deleteCompleted() async {
    if (kIsWeb) {
      final tasks = await _webLoad();
      tasks.removeWhere((t) => t.isCompleted);
      await _webSave(tasks);
      return;
    }
    final db = await _database;
    await db.delete(_table, where: 'isCompleted=?', whereArgs: [1]);
  }
}
