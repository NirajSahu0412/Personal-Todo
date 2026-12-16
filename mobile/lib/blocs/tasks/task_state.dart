part of 'task_bloc.dart';

enum LoadStatus { initial, loading, success, failure }

enum ActionStatus { idle, inProgress, success, failure }

class TaskState extends Equatable {
  const TaskState({
    this.status = LoadStatus.initial,
    this.tasks = const [],
    this.summary = const TaskSummary(),
    this.filter = const TaskFilter(),
    this.error,
    this.actionStatus = ActionStatus.idle,
    this.actionMessage,
  });

  final LoadStatus status;
  final List<Task> tasks;
  final TaskSummary summary;
  final TaskFilter filter;

  /// Why the last load failed.
  final String? error;

  /// Result of the last create / update / complete / delete action.
  final ActionStatus actionStatus;
  final String? actionMessage;

  /// Note: [error] and [actionMessage] are replaced on every copy
  /// (omitting them clears them); everything else keeps its value.
  TaskState copyWith({
    LoadStatus? status,
    List<Task>? tasks,
    TaskSummary? summary,
    TaskFilter? filter,
    String? error,
    ActionStatus? actionStatus,
    String? actionMessage,
  }) =>
      TaskState(
        status: status ?? this.status,
        tasks: tasks ?? this.tasks,
        summary: summary ?? this.summary,
        filter: filter ?? this.filter,
        error: error,
        actionStatus: actionStatus ?? this.actionStatus,
        actionMessage: actionMessage,
      );

  @override
  List<Object?> get props =>
      [status, tasks, summary, filter, error, actionStatus, actionMessage];
}
