// lib/models/task.dart

// Sentinel para diferenciar "não passou nada" de "passou null explicitamente" no copyWith
const _unset = Object();

class Task {
  final int? id;
  final String title;
  final String description;
  final bool isCompleted;
  final String priority;   // 'alta' | 'media' | 'baixa'
  final String category;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;

  Task({
    this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.priority = 'media',
    this.category = 'Geral',
    required this.createdAt,
    this.dueDate,
    this.completedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'isCompleted': isCompleted ? 1 : 0,
    'priority': priority,
    'category': category,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
    id: map['id'] as int?,
    title: map['title'] as String,
    description: map['description'] as String? ?? '',
    isCompleted: (map['isCompleted'] as int) == 1,
    priority: map['priority'] as String? ?? 'media',
    category: map['category'] as String? ?? 'Geral',
    createdAt: DateTime.parse(map['createdAt'] as String),
    dueDate: map['dueDate'] != null
        ? DateTime.parse(map['dueDate'] as String)
        : null,
    completedAt: map['completedAt'] != null
        ? DateTime.parse(map['completedAt'] as String)
        : null,
  );

  /// Use [clearDueDate] ou [clearCompletedAt] para setar esses campos como null.
  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? priority,
    String? category,
    DateTime? createdAt,
    Object? dueDate = _unset,
    Object? completedAt = _unset,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        isCompleted: isCompleted ?? this.isCompleted,
        priority: priority ?? this.priority,
        category: category ?? this.category,
        createdAt: createdAt ?? this.createdAt,
        dueDate: identical(dueDate, _unset)
            ? this.dueDate
            : dueDate as DateTime?,
        completedAt: identical(completedAt, _unset)
            ? this.completedAt
            : completedAt as DateTime?,
      );
}
