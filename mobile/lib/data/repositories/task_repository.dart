import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../models/task.dart';
import '../models/task_filter.dart';

class TaskRepository {
  TaskRepository(this._api);

  final ApiClient _api;

  Future<List<Task>> getTasks(TaskFilter filter) async {
    try {
      final search = filter.search.trim();
      final res = await _api.dio.get('/tasks', queryParameters: {
        if (filter.status != TaskStatusFilter.all) 'status': filter.status.name,
        if (filter.priority != null) 'priority': filter.priority!.name,
        if (search.isNotEmpty) 'search': search,
      });
      return (res.data['tasks'] as List)
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<TaskSummary> getSummary() async {
    try {
      final res = await _api.dio.get('/tasks/summary');
      return TaskSummary.fromJson(res.data['summary'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> create(TaskInput input) async {
    try {
      await _api.dio.post('/tasks', data: input.toJson());
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> update(String id, TaskInput input) async {
    try {
      await _api.dio.put('/tasks/$id', data: input.toJson());
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> setCompleted(String id, bool completed) async {
    try {
      await _api.dio.patch('/tasks/$id/completed', data: {'completed': completed});
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _api.dio.delete('/tasks/$id');
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
