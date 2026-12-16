import 'package:flutter/material.dart';

import '../../data/models/task.dart';

Color priorityColor(TaskPriority priority) => switch (priority) {
      TaskPriority.high => Colors.red.shade600,
      TaskPriority.medium => Colors.orange.shade700,
      TaskPriority.low => Colors.green.shade600,
    };

class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = priorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(32),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        priority.label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
