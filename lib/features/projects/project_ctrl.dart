import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repo.dart';
import '../../data/repositories/task_repo.dart';
import '../home/home_ctrl.dart';
import '../tasks/task_ctrl.dart';

final projectListProv = FutureProvider.autoDispose<List<Project>>((ref) async {
  final repo = ref.read(projectRepoProv);
  return repo.getAll();
});

final projectProv = FutureProvider.autoDispose
    .family<Project?, String>((ref, id) async {
  final repo = ref.read(projectRepoProv);
  return repo.getById(id);
});

final projectTaskCountProv = FutureProvider.autoDispose
    .family<ProjectTaskCount, String>((ref, projectId) async {
  final repo = ref.read(taskRepoProv);
  final total = await repo.count(projectId: projectId);
  final done = await repo.count(projectId: projectId, isDone: true);
  return ProjectTaskCount(total: total, done: done);
});

class ProjectTaskCount {
  final int total;
  final int done;

  ProjectTaskCount({required this.total, required this.done});
}

class ProjectCtrl {
  final ProjectRepo _repo;
  final Ref _ref;

  ProjectCtrl(this._repo, this._ref);

  Future<Project> create({
    required String name,
    String? desc,
    int color = 0xFF6366F1,
  }) async {
    final p = await _repo.create(
      name: name,
      desc: desc,
      color: color,
    );
    _refresh();
    return p;
  }

  Future<void> update(Project p) async {
    await _repo.update(p);
    _refresh();
  }

  Future<void> del(String id) async {
    await _repo.del(id);
    _refresh();
    _ref.invalidate(taskListProv);
    _ref.invalidate(filteredTasksProv);
    _ref.invalidate(statsProv);
  }

  void _refresh() {
    _ref.invalidate(projectListProv);
  }
}

final projectCtrlProv = Provider<ProjectCtrl>((ref) {
  return ProjectCtrl(ref.read(projectRepoProv), ref);
});
