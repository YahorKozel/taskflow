import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repo.dart';
import '../home/home_ctrl.dart';

final taskListProv = FutureProvider.autoDispose
    .family<List<Task>, String?>((ref, projectId) async {
  final repo = ref.read(taskRepoProv);
  return repo.getAll(projectId: projectId);
});

final taskProv = FutureProvider.autoDispose
    .family<Task?, String>((ref, id) async {
  final repo = ref.read(taskRepoProv);
  return repo.getById(id);
});

final taskFilterProv = StateProvider<TaskFilter>((ref) => TaskFilter.all);

enum TaskFilter { all, pending, done, today, overdue }

final filteredTasksProv = FutureProvider.autoDispose
    .family<List<Task>, String?>((ref, projectId) async {
  final repo = ref.read(taskRepoProv);
  final filter = ref.watch(taskFilterProv);
  final tasks = await repo.getAll(projectId: projectId);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));

  List<Task> filtered;
  switch (filter) {
    case TaskFilter.pending:
      filtered = tasks.where((t) => !t.isDone).toList();
    case TaskFilter.done:
      filtered = tasks.where((t) => t.isDone).toList();
    case TaskFilter.today:
      filtered = tasks.where((t) {
        if (t.dueDate == null) return false;
        return t.dueDate!.isAfter(today.subtract(const Duration(seconds: 1))) &&
               t.dueDate!.isBefore(tomorrow);
      }).toList();
    case TaskFilter.overdue:
      filtered = tasks.where((t) {
        if (t.dueDate == null || t.isDone) return false;
        return t.dueDate!.isBefore(today);
      }).toList();
    default:
      filtered = tasks;
  }

  filtered.sort((a, b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;

    if (a.dueDate != null && b.dueDate != null) {
      final dateCmp = a.dueDate!.compareTo(b.dueDate!);
      if (dateCmp != 0) return dateCmp;
    } else if (a.dueDate != null) {
      return -1;
    } else if (b.dueDate != null) {
      return 1;
    }

    final priorityCmp = b.priority.compareTo(a.priority);
    if (priorityCmp != 0) return priorityCmp;

    return b.createdAt.compareTo(a.createdAt);
  });

  return filtered;
});

class TaskCtrl {
  final TaskRepo _repo;
  final Ref _ref;

  TaskCtrl(this._repo, this._ref);

  Future<Task> create({
    required String title,
    String? desc,
    int priority = 0,
    DateTime? dueDate,
    String? projectId,
    String? filePath,
    String? fileName,
  }) async {
    final t = await _repo.create(
      title: title,
      desc: desc,
      priority: priority,
      dueDate: dueDate,
      projectId: projectId,
      filePath: filePath,
      fileName: fileName,
    );
    _refresh();
    return t;
  }

  Future<void> update(Task t) async {
    await _repo.update(t);
    _refresh();
  }

  Future<void> toggle(Task t) async {
    await _repo.toggle(t);
    _refresh();
  }

  Future<void> del(String id) async {
    await _repo.del(id);
    _refresh();
  }

  void _refresh() {
    _ref.invalidate(taskListProv);
    _ref.invalidate(filteredTasksProv);
    _ref.invalidate(statsProv);
  }
}

final taskCtrlProv = Provider<TaskCtrl>((ref) {
  return TaskCtrl(ref.read(taskRepoProv), ref);
});
