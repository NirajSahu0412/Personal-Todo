import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api_exception.dart';
import '../../data/models/task.dart';
import '../../data/models/task_filter.dart';
import '../../data/repositories/task_repository.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc(this._repo) : super(const TaskState()) {
    // restartable: a newer search/filter request cancels the one still in flight
    on<TasksRequested>(_onRequested, transformer: restartable());
    on<TaskSaved>(_onSaved);
    on<TaskCompletionChanged>(_onCompletionChanged);
    on<TaskDeleted>(_onDeleted);
    on<TasksCleared>((event, emit) => emit(const TaskState()));
  }

  final TaskRepository _repo;

  Future<void> _onRequested(TasksRequested event, Emitter<TaskState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, filter: event.filter));
    await _fetch(emit);
  }

  Future<void> _onSaved(TaskSaved event, Emitter<TaskState> emit) async {
    emit(state.copyWith(actionStatus: ActionStatus.inProgress));
    try {
      if (event.id == null) {
        await _repo.create(event.input);
      } else {
        await _repo.update(event.id!, event.input);
      }
      emit(state.copyWith(
        actionStatus: ActionStatus.success,
        actionMessage: event.id == null ? 'Task created' : 'Task updated',
      ));
      await _fetch(emit);
    } on ApiException catch (e) {
      emit(state.copyWith(actionStatus: ActionStatus.failure, actionMessage: e.message));
    }
  }

  Future<void> _onCompletionChanged(
    TaskCompletionChanged event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(actionStatus: ActionStatus.inProgress));
    try {
      await _repo.setCompleted(event.id, event.completed);
      emit(state.copyWith(
        actionStatus: ActionStatus.success,
        actionMessage: event.completed ? 'Task completed' : 'Task reopened',
      ));
      await _fetch(emit);
    } on ApiException catch (e) {
      emit(state.copyWith(actionStatus: ActionStatus.failure, actionMessage: e.message));
    }
  }

  Future<void> _onDeleted(TaskDeleted event, Emitter<TaskState> emit) async {
    emit(state.copyWith(actionStatus: ActionStatus.inProgress));
    try {
      await _repo.delete(event.id);
      emit(state.copyWith(actionStatus: ActionStatus.success, actionMessage: 'Task deleted'));
      await _fetch(emit);
    } on ApiException catch (e) {
      emit(state.copyWith(actionStatus: ActionStatus.failure, actionMessage: e.message));
    }
  }

  Future<void> _fetch(Emitter<TaskState> emit) async {
    try {
      final tasks = await _repo.getTasks(state.filter);
      final summary = await _repo.getSummary();
      emit(state.copyWith(status: LoadStatus.success, tasks: tasks, summary: summary));
    } on ApiException catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: e.message));
    }
  }
}
