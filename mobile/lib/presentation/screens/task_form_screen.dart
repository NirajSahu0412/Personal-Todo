import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../blocs/tasks/task_bloc.dart';
import '../../core/validators.dart';
import '../../data/models/task.dart';

/// Create a task, or edit one when [task] is provided.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task});

  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late TaskPriority _priority;
  DateTime? _due;
  bool _dueMissing = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _priority = task?.priority ?? TaskPriority.medium;
    _due = task?.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final initial = _due ?? now.add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _due = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _dueMissing = false;
    });
  }

  void _save() {
    final valid = _formKey.currentState!.validate();
    if (_due == null) setState(() => _dueMissing = true);
    if (!valid || _due == null) return;

    context.read<TaskBloc>().add(TaskSaved(
          TaskInput(
            title: _title.text.trim(),
            description: _description.text.trim(),
            priority: _priority,
            dueDate: _due!,
          ),
          id: widget.task?.id,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<TaskBloc, TaskState>(
      // Close the form once the save succeeded (errors are shown as a snackbar by the app)
      listenWhen: (p, c) =>
          p.actionStatus != c.actionStatus && c.actionStatus == ActionStatus.success,
      listener: (context, state) {
        if (context.canPop()) context.pop();
      },
      buildWhen: (p, c) => p.actionStatus != c.actionStatus,
      builder: (context, state) {
        final saving = state.actionStatus == ActionStatus.inProgress;
        return Scaffold(
          appBar: AppBar(title: Text(_isEditing ? 'Edit task' : 'New task')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _title,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.required(v, 'Title'),
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _description,
                    maxLength: 1000,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Priority', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SegmentedButton<TaskPriority>(
                    segments: [
                      for (final p in TaskPriority.values)
                        ButtonSegment(value: p, label: Text(p.label)),
                    ],
                    selected: {_priority},
                    onSelectionChanged: (s) => setState(() => _priority = s.first),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDue,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Due date and time',
                        prefixIcon: const Icon(Icons.event),
                        errorText: _dueMissing ? 'Choose a due date and time' : null,
                      ),
                      child: Text(
                        _due == null
                            ? 'Tap to choose'
                            : DateFormat('EEE, d MMM y  h:mm a').format(_due!),
                        style: _due == null
                            ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: saving ? null : _save,
                    child: saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_isEditing ? 'Save changes' : 'Create task'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
