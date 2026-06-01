import 'dart:convert';

class SubTask {
  final String id;
  String title;
  bool isDone;

  SubTask({required this.id, required this.title, this.isDone = false});

  SubTask copyWith({String? title, bool? isDone}) =>
      SubTask(id: id, title: title ?? this.title, isDone: isDone ?? this.isDone);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'isDone': isDone};

  factory SubTask.fromJson(Map<String, dynamic> j) =>
      SubTask(id: j['id'] ?? '', title: j['title'] ?? '', isDone: j['isDone'] ?? false);
}

class Task {
  final String id;
  String title;
  String description;
  bool isDone;
  String categoryId;        // references TaskCategory.id
  final DateTime date;      // creation date (used for "today" grouping)
  DateTime? deadline;       // optional due date
  DateTime? completedAt;
  List<SubTask> subTasks;
  int priority;             // 0=none, 1=low, 2=med, 3=high
  int sortOrder;            // manual ordering within the day

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
    required this.categoryId,
    required this.date,
    this.deadline,
    this.completedAt,
    List<SubTask>? subTasks,
    this.priority = 0,
    this.sortOrder = 0,
  }) : subTasks = subTasks ?? [];

  int get subDone => subTasks.where((s) => s.isDone).length;
  int get subTotal => subTasks.length;
  double get subProgress => subTotal == 0 ? 0 : subDone / subTotal;

  bool get isOverdue {
    if (isDone) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(date.year, date.month, date.day);
    // Task from a past day that was never completed
    if (taskDay.isBefore(today)) return true;
    // Task with a deadline that has passed
    if (deadline != null) {
      final dueDay = DateTime(deadline!.year, deadline!.month, deadline!.day);
      return dueDay.isBefore(today);
    }
    return false;
  }

  Task copyWith({
    String? title,
    String? description,
    bool? isDone,
    String? categoryId,
    DateTime? deadline,
    bool clearDeadline = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    List<SubTask>? subTasks,
    int? priority,
    int? sortOrder,
  }) =>
      Task(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        isDone: isDone ?? this.isDone,
        categoryId: categoryId ?? this.categoryId,
        date: date,
        deadline: clearDeadline ? null : (deadline ?? this.deadline),
        completedAt:
            clearCompletedAt ? null : (completedAt ?? this.completedAt),
        subTasks: subTasks ?? List.from(this.subTasks),
        priority: priority ?? this.priority,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'isDone': isDone,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'deadline': deadline?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'subTasks': subTasks.map((s) => s.toJson()).toList(),
        'priority': priority,
        'sortOrder': sortOrder,
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'],
        title: j['title'],
        description: j['description'] ?? '',
        isDone: j['isDone'] ?? false,
        // backward-compat: old data had 'category' (enum name)
        categoryId: j['categoryId'] ?? j['category'] ?? 'personal',
        date: DateTime.parse(j['date']),
        deadline:
            j['deadline'] != null ? DateTime.parse(j['deadline']) : null,
        completedAt: j['completedAt'] != null
            ? DateTime.parse(j['completedAt'])
            : null,
        subTasks: j['subTasks'] != null
            ? (j['subTasks'] as List)
                .map((s) => SubTask.fromJson(s))
                .toList()
            : [],
        priority: j['priority'] ?? 0,
        sortOrder: j['sortOrder'] ?? 0,
      );

  static List<Task> listFromJson(String source) {
    final list = json.decode(source) as List;
    return list.map((e) => Task.fromJson(e)).toList();
  }

  static String listToJson(List<Task> tasks) =>
      json.encode(tasks.map((e) => e.toJson()).toList());
}
