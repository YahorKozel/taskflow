import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/router/router.dart';
import '../../core/theme/colors.dart';
import '../../data/models/task.dart';
import '../../shared/widgets/empty.dart';
import '../../shared/widgets/loading.dart';
import '../../shared/widgets/task_tile.dart';
import '../../shared/widgets/btn.dart';
import 'task_ctrl.dart';

class TaskListScreen extends ConsumerWidget {
  final String? projectId;

  const TaskListScreen({super.key, this.projectId});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final state = ref.watch(filteredTasksProv(projectId));
    final filter = ref.watch(taskFilterProv);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tasks, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          PopupMenuButton<TaskFilter>(
            icon: const Icon(Icons.filter_list),
            initialValue: filter,
            onSelected: (v) => ref.read(taskFilterProv.notifier).state = v,
            itemBuilder: (_) => [
              _filterItem(TaskFilter.all, l.all, Icons.list),
              _filterItem(TaskFilter.pending, l.pending, Icons.pending_actions),
              _filterItem(TaskFilter.done, l.done, Icons.check_circle),
              _filterItem(TaskFilter.today, l.today, Icons.today),
              _filterItem(TaskFilter.overdue, l.overdue, Icons.warning),
            ],
          ),
        ],
      ),
      body: state.when(
        data: (tasks) => tasks.isEmpty
            ? Empty(
                icon: Icons.task_alt,
                title: l.noTasks,
                subtitle: l.getStarted,
              )
            : _TaskList(tasks: tasks, projectId: projectId),
        loading: () => const Loading(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(filteredTasksProv(projectId)),
        ),
      ),
      floatingActionButton: BtnFloat(
        icon: Icons.add,
        onTap: () => ctx.push(Routes.taskAdd),
        tooltip: l.addTask,
      ),
    );
  }

  PopupMenuItem<TaskFilter> _filterItem(TaskFilter f, String text, IconData icon) {
    return PopupMenuItem(
      value: f,
      child: Row(
        children: [
          Icon(icon, size: 18, color: C.textSecondary),
          const SizedBox(width: 12),
          Text(text),
        ],
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  final List<Task> tasks;
  final String? projectId;

  const _TaskList({required this.tasks, this.projectId});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final l = L.of(ctx)!;
    final ctrl = ref.read(taskCtrlProv);

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (_, i) {
        final task = tasks[i];
        return Dismissible(
          key: Key(task.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: C.red,
              borderRadius: BorderRadius.circular(C.radiusInner),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) => _confirmDel(ctx, l),
          onDismissed: (_) => ctrl.del(task.id),
          child: TaskTile(
            task: task,
            onTap: () => ctx.push(Routes.taskEdit(task.id)),
            onToggle: () => ctrl.toggle(task),
          ),
        );
      },
    );
  }

  Future<bool> _confirmDel(BuildContext ctx, L l) async {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final res = await showDialog<bool>(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: isDark ? C.bgCard : null,
        title: Text(l.delete),
        content: Text(l.confirmDel),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l.no),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: C.red),
            child: Text(l.yes),
          ),
        ],
      ),
    );
    return res ?? false;
  }
}
