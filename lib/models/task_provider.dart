// lib/models/task_provider.dart

import 'package:flutter/foundation.dart';
import 'task.dart';
import '../database/database_helper.dart';

class TaskProvider extends ChangeNotifier {
  final _db = DatabaseHelper();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String _search = '';
  String _category = 'Todas';
  Map<String, int> _stats = {'total': 0, 'completed': 0, 'pending': 0, 'overdue': 0};
  List<Map<String, dynamic>> _completedByDay = [];
  List<Map<String, dynamic>> _byCategory = [];

  List<Task> get tasks => _filtered;
  bool get isLoading => _isLoading;
  String get selectedCategory => _category;
  Map<String, int> get stats => _stats;
  List<Map<String, dynamic>> get completedByDay => _completedByDay;
  List<Map<String, dynamic>> get byCategory => _byCategory;

  static const List<String> categories = [
    'Todas', 'Geral', 'Estudos', 'Trabalho', 'Pessoal', 'Saúde', 'Finanças',
  ];

  List<Task> get _filtered {
    var list = _tasks;
    if (_category != 'Todas') {
      list = list.where((t) => t.category == _category).toList();
    }
    if (_search.isNotEmpty) {
      list = list.where((t) =>
        t.title.toLowerCase().contains(_search.toLowerCase()) ||
        t.description.toLowerCase().contains(_search.toLowerCase())).toList();
    }
    return list;
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    _tasks = await _db.getAllTasks();
    _stats = await _db.getStats();
    _completedByDay = await _db.getCompletedByDay(7);
    _byCategory = await _db.getByCategory();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final id = await _db.insertTask(task);
    _tasks.insert(0, task.copyWith(id: id));
    await _refresh();
  }

  Future<void> updateTask(Task task) async {
    await _db.updateTask(task);
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) { _tasks[i] = task; await _refresh(); }
  }

  Future<void> toggleTask(Task task) async {
    final done = !task.isCompleted;
    await _db.toggleTask(task.id!, done);
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) {
      _tasks[i] = task.copyWith(
        isCompleted: done,
        completedAt: done ? DateTime.now() : null,
      );
      await _refresh();
    }
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    await _refresh();
  }

  Future<void> deleteCompleted() async {
    await _db.deleteCompleted();
    _tasks.removeWhere((t) => t.isCompleted);
    await _refresh();
  }

  Future<void> _refresh() async {
    _stats = await _db.getStats();
    _completedByDay = await _db.getCompletedByDay(7);
    _byCategory = await _db.getByCategory();
    notifyListeners();
  }

  void setSearch(String q) { _search = q; notifyListeners(); }
  void setCategory(String c) { _category = c; notifyListeners(); }
}
