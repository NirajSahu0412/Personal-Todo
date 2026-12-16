import 'package:equatable/equatable.dart';

import 'task.dart';

enum TaskStatusFilter {
  all,
  pending,
  upcoming,
  overdue,
  completed;

  String get label => switch (this) {
        TaskStatusFilter.all => 'All',
        TaskStatusFilter.pending => 'Pending',
        TaskStatusFilter.upcoming => 'Upcoming',
        TaskStatusFilter.overdue => 'Overdue',
        TaskStatusFilter.completed => 'Completed',
      };
}

class TaskFilter extends Equatable {
  const TaskFilter({
    this.status = TaskStatusFilter.all,
    this.priority,
    this.search = '',
  });

  final TaskStatusFilter status;
  final TaskPriority? priority;
  final String search;

  TaskFilter copyWith({
    TaskStatusFilter? status,
    TaskPriority? priority,
    bool clearPriority = false,
    String? search,
  }) =>
      TaskFilter(
        status: status ?? this.status,
        priority: clearPriority ? null : (priority ?? this.priority),
        search: search ?? this.search,
      );

  @override
  List<Object?> get props => [status, priority, search];
}
