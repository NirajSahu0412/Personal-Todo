part of 'task_bloc.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

/// Loads tasks. Pass [filter] to change the search / status / priority filter.
class TasksRequested extends TaskEvent {
  const TasksRequested({this.filter});

  final TaskFilter? filter;

  @override
  List<Object?> get props => [filter];
}

/// Creates a task, or updates it when [id] is given.
class TaskSaved extends TaskEvent {
  const TaskSaved(this.input, {this.id});

  final TaskInput input;
  final String? id;

  @override
  List<Object?> get props => [input, id];
}

class TaskCompletionChanged extends TaskEvent {
  const TaskCompletionChanged(this.id, this.completed);

  final String id;
  final bool completed;

  @override
  List<Object?> get props => [id, completed];
}

class TaskDeleted extends TaskEvent {
  const TaskDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Dispatched on logout so the next user never sees the previous user's tasks.
class TasksCleared extends TaskEvent {
  const TasksCleared();
}
