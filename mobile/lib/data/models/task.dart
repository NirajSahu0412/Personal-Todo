import 'package:equatable/equatable.dart';

enum TaskPriority {
  low,
  medium,
  high;

  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.completed,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final DateTime dueDate;
  final bool completed;
  final DateTime? completedAt;

  bool get isOverdue => !completed && dueDate.isBefore(DateTime.now());

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        priority: TaskPriority.values.byName(json['priority'] as String),
        dueDate: DateTime.parse(json['dueDate'] as String).toLocal(),
        completed: json['completed'] as bool,
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String).toLocal(),
      );

  @override
  List<Object?> get props =>
      [id, title, description, priority, dueDate, completed, completedAt];
}

/// Data the user enters when creating or editing a task.
class TaskInput {
  const TaskInput({
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
  });

  final String title;
  final String description;
  final TaskPriority priority;
  final DateTime dueDate;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'priority': priority.name,
        'dueDate': dueDate.toUtc().toIso8601String(),
      };
}

class TaskSummary extends Equatable {
  const TaskSummary({
    this.pending = 0,
    this.completed = 0,
    this.overdue = 0,
    this.upcoming = 0,
  });

  final int pending;
  final int completed;
  final int overdue;
  final int upcoming;

  int get total => pending + completed;

  factory TaskSummary.fromJson(Map<String, dynamic> json) => TaskSummary(
        pending: json['pending'] as int,
        completed: json['completed'] as int,
        overdue: json['overdue'] as int,
        upcoming: json['upcoming'] as int,
      );

  @override
  List<Object?> get props => [pending, completed, overdue, upcoming];
}
