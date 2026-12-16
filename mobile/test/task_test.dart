import 'package:flutter_test/flutter_test.dart';
import 'package:personal_todo/data/models/task.dart';


Map<String, dynamic> _json({required DateTime due, bool completed = false}) => {
      'id': 'abc123',
      'title': 'Pay bills',
      'description': '',
      'priority': 'high',
      'dueDate': due.toUtc().toIso8601String(),
      'completed': completed,
      'completedAt': null,
    };

void main() {
  test('Task.fromJson parses fields and flags overdue tasks', () {
    final task = Task.fromJson(_json(due: DateTime.now().subtract(const Duration(days: 1))));
    expect(task.title, 'Pay bills');
    expect(task.priority, TaskPriority.high);
    expect(task.isOverdue, isTrue);
  });

  test('a completed task is never overdue', () {
    final task = Task.fromJson(
      _json(due: DateTime.now().subtract(const Duration(days: 1)), completed: true),
    );
    expect(task.isOverdue, isFalse);
  });

  test('a task due in the future is not overdue', () {
    final task = Task.fromJson(_json(due: DateTime.now().add(const Duration(days: 1))));
    expect(task.isOverdue, isFalse);
  });
}
