import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../models/settings.dart';

const _tasksKey = 'tasks_v2';
const _catsKey = 'categories_v1';
const _settingsKey = 'settings_v1';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<TaskCategory> _categories = [];
  AppSettings _settings = const AppSettings();
  bool _loaded = false;

  List<Task> get allTasks => List.unmodifiable(_tasks);
  List<TaskCategory> get categories => List.unmodifiable(_categories);
  AppSettings get settings => _settings;
  bool get loaded => _loaded;

  TaskCategory? categoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return _categories.isNotEmpty ? _categories.first : null;
    }
  }

  // ── Today ─────────────────────────────────────────────────────────────────

  List<Task> tasksForDate(DateTime date) {
    final d = _dateOnly(date);
    final list = _tasks.where((t) => _dateOnly(t.date) == d).toList();
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  List<Task> get todayTasks => tasksForDate(DateTime.now());
  int get todayDone => pendingAndOverdueTasks.where((t) => t.isDone).length + todayTasks.where((t) => t.isDone).length;
  int get todayTotal => pendingAndOverdueTasks.length + todayTasks.where((t) => t.isDone).length;
  double get todayProgress => todayTotal == 0 ? 0 : todayDone / todayTotal;

  /// All non-done tasks for today PLUS overdue tasks from past days,
  /// merged into a single list sorted by sortOrder then date.
  List<Task> get pendingAndOverdueTasks {
    final today = _dateOnly(DateTime.now());
    final todayPending = todayTasks.where((t) => !t.isDone).toList();
    final overdue = _tasks.where((t) {
      if (t.isDone) return false;
      final taskDay = _dateOnly(t.date);
      return taskDay.isBefore(today);
    }).toList();
    // Merge: overdue at top (sorted by date desc), then today's pending
    overdue.sort((a, b) => b.date.compareTo(a.date));
    return [...overdue, ...todayPending];
  }

  List<Task> get overdueTasks {
    final today = _dateOnly(DateTime.now());
    return _tasks.where((t) {
      if (t.isDone) return false;
      final taskDay = _dateOnly(t.date);
      return taskDay.isBefore(today);
    }).toList();
  }

  // ── Task CRUD ─────────────────────────────────────────────────────────────

  Future<void> addTask({
    required String title,
    required String categoryId,
    String description = '',
    DateTime? deadline,
    List<SubTask>? subTasks,
    int priority = 0,
  }) async {
    final newSortOrder = todayTasks.length;
    final task = Task(
      id: const Uuid().v4(),
      title: title,
      description: description,
      categoryId: categoryId,
      date: DateTime.now(),
      deadline: deadline,
      subTasks: subTasks ?? [],
      priority: priority,
      sortOrder: newSortOrder,
    );
    _tasks.add(task);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final t = _tasks[idx];
    _tasks[idx] = t.copyWith(
      isDone: !t.isDone,
      completedAt: !t.isDone ? DateTime.now() : null,
      clearCompletedAt: t.isDone,
    );
    await _saveTasks();
    notifyListeners();
  }

  Future<void> updateTask(Task updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    notifyListeners();
  }

  /// Reorder tasks within a day. [orderedIds] is the new ID order for that date.
  Future<void> reorderDayTasks(DateTime date, List<String> orderedIds) async {
    for (var i = 0; i < orderedIds.length; i++) {
      final idx = _tasks.indexWhere((t) => t.id == orderedIds[i]);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(sortOrder: i);
      }
    }
    await _saveTasks();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _tasks.clear();
    await _saveTasks();
    notifyListeners();
  }

  // ── SubTask CRUD ──────────────────────────────────────────────────────────

  Future<void> addSubTask(String taskId, String title) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final sub = SubTask(id: const Uuid().v4(), title: title);
    final updated = List<SubTask>.from(_tasks[idx].subTasks)..add(sub);
    _tasks[idx] = _tasks[idx].copyWith(subTasks: updated);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> toggleSubTask(String taskId, String subId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final subs = _tasks[idx].subTasks.map((s) {
      return s.id == subId ? s.copyWith(isDone: !s.isDone) : s;
    }).toList();
    _tasks[idx] = _tasks[idx].copyWith(subTasks: subs);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteSubTask(String taskId, String subId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final subs =
        _tasks[idx].subTasks.where((s) => s.id != subId).toList();
    _tasks[idx] = _tasks[idx].copyWith(subTasks: subs);
    await _saveTasks();
    notifyListeners();
  }

  // ── Category CRUD ─────────────────────────────────────────────────────────

  Future<void> addCategory(
      {required String name,
      required String colorHex,
      required String icon}) async {
    final cat = TaskCategory(
        id: const Uuid().v4(), name: name, colorHex: colorHex, icon: icon);
    _categories.add(cat);
    await _saveCategories();
    notifyListeners();
  }

  Future<void> updateCategory(TaskCategory updated) async {
    final idx = _categories.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _categories[idx] = updated;
    await _saveCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    if (_categories.length <= 1) return; // keep at least one
    _categories.removeWhere((c) => c.id == id);
    // Reassign tasks to first remaining category
    final fallback = _categories.first.id;
    for (var i = 0; i < _tasks.length; i++) {
      if (_tasks[i].categoryId == id) {
        _tasks[i] = _tasks[i].copyWith(categoryId: fallback);
      }
    }
    await _saveCategories();
    await _saveTasks();
    notifyListeners();
  }

  // ── Statistics ────────────────────────────────────────────────────────────

  DateTime? get firstTaskDate {
    if (_tasks.isEmpty) return null;
    return _tasks.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
  }

  int get totalDaysSinceFirst {
    final first = firstTaskDate;
    if (first == null) return 0;
    return DateTime.now().difference(first).inDays + 1;
  }

  int get totalCompleted => _tasks.where((t) => t.isDone).length;

  double get overallRate {
    if (_tasks.isEmpty) return 0;
    return totalCompleted / _tasks.length;
  }

  int get currentStreak {
    int streak = 0;
    DateTime cursor = _dateOnly(DateTime.now());
    while (true) {
      final dayTasks = tasksForDate(cursor);
      if (dayTasks.isEmpty) break;
      final rate =
          dayTasks.where((t) => t.isDone).length / dayTasks.length;
      if (rate < 0.5) break;
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    if (_tasks.isEmpty) return 0;
    final first = firstTaskDate!;
    int best = 0, current = 0;
    DateTime cursor = _dateOnly(first);
    final today = _dateOnly(DateTime.now());
    while (!cursor.isAfter(today)) {
      final dayTasks = tasksForDate(cursor);
      if (dayTasks.isNotEmpty) {
        final rate =
            dayTasks.where((t) => t.isDone).length / dayTasks.length;
        if (rate >= 0.5) {
          current++;
          if (current > best) best = current;
        } else {
          current = 0;
        }
      } else {
        current = 0;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return best;
  }

  Map<int, Map<String, int>> get weekdayStats {
    final map = <int, Map<String, int>>{};
    for (var i = 1; i <= 7; i++) map[i] = {'done': 0, 'total': 0};
    for (final t in _tasks) {
      final wd = t.date.weekday;
      map[wd]!['total'] = map[wd]!['total']! + 1;
      if (t.isDone) map[wd]!['done'] = map[wd]!['done']! + 1;
    }
    return map;
  }

  Map<String, double> get heatmapData {
    final map = <String, double>{};
    final byDate = <String, List<Task>>{};
    for (final t in _tasks) {
      final key = _isoDate(t.date);
      byDate.putIfAbsent(key, () => []).add(t);
    }
    for (final entry in byDate.entries) {
      final total = entry.value.length;
      final done = entry.value.where((t) => t.isDone).length;
      map[entry.key] = total == 0 ? 0 : done / total;
    }
    return map;
  }

  List<Task> filteredTasks(int? days) {
    if (days == null) return _tasks;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _tasks.where((t) => t.date.isAfter(cutoff)).toList();
  }

  int totalCompletedFor(int? days) =>
      filteredTasks(days).where((t) => t.isDone).length;

  double overallRateFor(int? days) {
    final list = filteredTasks(days);
    if (list.isEmpty) return 0;
    return list.where((t) => t.isDone).length / list.length;
  }

  Map<int, Map<String, int>> weekdayStatsFor(int? days) {
    final map = <int, Map<String, int>>{};
    for (var i = 1; i <= 7; i++) map[i] = {'done': 0, 'total': 0};
    for (final t in filteredTasks(days)) {
      final wd = t.date.weekday;
      map[wd]!['total'] = map[wd]!['total']! + 1;
      if (t.isDone) map[wd]!['done'] = map[wd]!['done']! + 1;
    }
    return map;
  }

  List<DaySummary> get daySummaries {
    final byDate = <String, List<Task>>{};
    for (final t in _tasks) {
      final key = _isoDate(t.date);
      byDate.putIfAbsent(key, () => []).add(t);
    }
    final summaries = byDate.entries.map((e) {
      final date = DateTime.parse(e.key);
      final total = e.value.length;
      final done = e.value.where((t) => t.isDone).length;
      return DaySummary(date: date, done: done, total: total);
    }).toList();
    summaries.sort((a, b) => b.date.compareTo(a.date));
    return summaries;
  }

  Map<String, List<DaySummary>> get summariesByMonth {
    final result = <String, List<DaySummary>>{};
    for (final s in daySummaries) {
      final key = '${_monthName(s.date.month)} ${s.date.year}';
      result.putIfAbsent(key, () => []).add(s);
    }
    return result;
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  Future<void> updateSettings(AppSettings s) async {
    _settings = s;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(s.toJson()));
    notifyListeners();
  }

  // ── Import / Export ───────────────────────────────────────────────────────

  String exportJson() {
    return jsonEncode({
      'tasks': jsonDecode(Task.listToJson(_tasks)),
      'categories': jsonDecode(TaskCategory.listToJson(_categories)),
    });
  }

  Future<String> importJson(String src) async {
    try {
      final decoded = jsonDecode(src);
      List<Task> importedTasks;
      List<TaskCategory> importedCats;

      if (decoded is Map) {
        importedTasks = (decoded['tasks'] as List? ?? [])
            .map((e) => Task.fromJson(e))
            .toList();
        importedCats = (decoded['categories'] as List? ?? [])
            .map((e) => TaskCategory.fromJson(e))
            .toList();
      } else {
        // Legacy: plain list of tasks
        importedTasks = (decoded as List).map((e) => Task.fromJson(e)).toList();
        importedCats = [];
      }

      final existingTaskIds = _tasks.map((t) => t.id).toSet();
      int addedTasks = 0;
      for (final t in importedTasks) {
        if (!existingTaskIds.contains(t.id)) {
          _tasks.add(t);
          addedTasks++;
        }
      }

      final existingCatIds = _categories.map((c) => c.id).toSet();
      int addedCats = 0;
      for (final c in importedCats) {
        if (!existingCatIds.contains(c.id)) {
          _categories.add(c);
          addedCats++;
        }
      }

      await _saveTasks();
      await _saveCategories();
      notifyListeners();
      return 'Importado: $addedTasks tarefa(s) e $addedCats categoria(s).';
    } catch (e) {
      return 'Erro ao importar: arquivo inválido.';
    }
  }

  // ── Persistence ───────────────────────────────────────────────────────────

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // Tasks
    final rawTasks = prefs.getString(_tasksKey);
    if (rawTasks != null) {
      try {
        _tasks = Task.listFromJson(rawTasks);
      } catch (_) {
        _tasks = [];
      }
    }

    // Categories
    final rawCats = prefs.getString(_catsKey);
    if (rawCats != null) {
      try {
        _categories = TaskCategory.listFromJson(rawCats);
      } catch (_) {
        _categories = TaskCategory.defaults;
      }
    } else {
      _categories = TaskCategory.defaults;
    }

    // Settings
    final rawSettings = prefs.getString(_settingsKey);
    if (rawSettings != null) {
      try {
        _settings = AppSettings.fromJson(jsonDecode(rawSettings));
      } catch (_) {}
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tasksKey, Task.listToJson(_tasks));
  }

  Future<void> _saveCategories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_catsKey, TaskCategory.listToJson(_categories));
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _monthName(int m) {
    const names = [
      '', 'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    return names[m];
  }
}

class DaySummary {
  final DateTime date;
  final int done;
  final int total;
  const DaySummary({required this.date, required this.done, required this.total});
  double get rate => total == 0 ? 0 : done / total;
}
