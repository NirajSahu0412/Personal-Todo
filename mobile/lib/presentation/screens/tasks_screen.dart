import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/tasks/task_bloc.dart';
import '../../data/models/task.dart';
import '../../data/models/task_filter.dart';
import '../widgets/priority_chip.dart';
import '../widgets/task_tile.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(const TasksRequested());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {}); // refresh the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final bloc = context.read<TaskBloc>();
      bloc.add(TasksRequested(filter: bloc.state.filter.copyWith(search: value)));
    });
  }

  void _clearSearch() {
    _search.clear();
    _onSearchChanged('');
  }

  Future<void> _refresh() async {
    final bloc = context.read<TaskBloc>();
    bloc.add(const TasksRequested());
    await bloc.stream.firstWhere((s) => s.status != LoadStatus.loading);
  }

  int _count(TaskSummary s, TaskStatusFilter f) => switch (f) {
        TaskStatusFilter.all => s.total,
        TaskStatusFilter.pending => s.pending,
        TaskStatusFilter.upcoming => s.upcoming,
        TaskStatusFilter.overdue => s.overdue,
        TaskStatusFilter.completed => s.completed,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tasks/new'),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search tasks',
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                              onPressed: _clearSearch,
                            ),
                    ),
                  ),
                ),
                BlocBuilder<TaskBloc, TaskState>(
                  buildWhen: (p, c) => p.filter.priority != c.filter.priority,
                  builder: (context, state) {
                    final active = state.filter.priority;
                    return PopupMenuButton<String>(
                      tooltip: 'Filter by priority',
                      icon: Icon(
                        active == null ? Icons.filter_list : Icons.filter_alt,
                        color: active == null ? null : priorityColor(active),
                      ),
                      onSelected: (value) {
                        final filter = state.filter;
                        context.read<TaskBloc>().add(TasksRequested(
                              filter: value == 'all'
                                  ? filter.copyWith(clearPriority: true)
                                  : filter.copyWith(priority: TaskPriority.values.byName(value)),
                            ));
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'all', child: Text('All priorities')),
                        for (final p in TaskPriority.values)
                          PopupMenuItem(value: p.name, child: Text('${p.label} priority')),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: BlocBuilder<TaskBloc, TaskState>(
              buildWhen: (p, c) => p.summary != c.summary || p.filter.status != c.filter.status,
              builder: (context, state) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final f in TaskStatusFilter.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: ChoiceChip(
                        label: Text('${f.label} (${_count(state.summary, f)})'),
                        selected: state.filter.status == f,
                        onSelected: (_) => context.read<TaskBloc>().add(
                              TasksRequested(filter: state.filter.copyWith(status: f)),
                            ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<TaskBloc, TaskState>(
              buildWhen: (p, c) =>
                  p.tasks != c.tasks || p.status != c.status || p.error != c.error,
              builder: (context, state) {
                if (state.tasks.isEmpty &&
                    (state.status == LoadStatus.loading || state.status == LoadStatus.initial)) {
                  return const Center(child: CircularProgressIndicator());
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: _buildList(context, state),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, TaskState state) {
    final theme = Theme.of(context);

    if (state.tasks.isEmpty) {
      final failed = state.status == LoadStatus.failure;
      final filtered = state.filter != const TaskFilter();
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 80),
          Icon(
            failed ? Icons.cloud_off : Icons.inbox_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            failed
                ? (state.error ?? 'Could not load your tasks.')
                : filtered
                    ? 'No tasks match these filters.'
                    : 'No tasks yet. Tap New task to add your first one.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          if (failed) ...[
            const SizedBox(height: 16),
            Center(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(120, 44)),
                onPressed: () => context.read<TaskBloc>().add(const TasksRequested()),
                child: const Text('Try again'),
              ),
            ),
          ],
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 4, bottom: 96),
      itemCount: state.tasks.length + (state.status == LoadStatus.failure ? 1 : 0),
      itemBuilder: (context, index) {
        if (state.status == LoadStatus.failure && index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              "Couldn't refresh: ${state.error ?? 'unknown error'}",
              style: TextStyle(color: theme.colorScheme.error),
            ),
          );
        }
        final offset = state.status == LoadStatus.failure ? 1 : 0;
        return TaskTile(key: ValueKey(state.tasks[index - offset].id), task: state.tasks[index - offset]);
      },
    );
  }
}
