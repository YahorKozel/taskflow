import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/task.dart';
import '../../models/project.dart';

const taskBox = 'tasks';
const projectBox = 'projects';

Future<void> initDb() async {
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(ProjectAdapter());
  await Hive.openBox<Task>(taskBox);
  await Hive.openBox<Project>(projectBox);
}

class DbService {
  Box<Task> get _tasks => Hive.box<Task>(taskBox);
  Box<Project> get _projects => Hive.box<Project>(projectBox);

  Future<List<Task>> getTasks({String? projectId, bool? isDone}) async {
    var list = _tasks.values.toList();
    if (projectId != null) {
      list = list.where((t) => t.projectId == projectId).toList();
    }
    if (isDone != null) {
      list = list.where((t) => t.isDone == isDone).toList();
    }
    return list;
  }

  Future<Task?> getTask(String id) async {
    try {
      return _tasks.values.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTask(Task t) async {
    final idx = _tasks.values.toList().indexWhere((x) => x.id == t.id);
    if (idx >= 0) {
      await _tasks.putAt(idx, t);
    } else {
      await _tasks.add(t);
    }
  }

  Future<void> delTask(String id) async {
    final idx = _tasks.values.toList().indexWhere((t) => t.id == id);
    if (idx >= 0) {
      await _tasks.deleteAt(idx);
    }
  }

  Future<List<Project>> getProjects() async {
    return _projects.values.toList();
  }

  Future<Project?> getProject(String id) async {
    try {
      return _projects.values.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProject(Project p) async {
    final idx = _projects.values.toList().indexWhere((x) => x.id == p.id);
    if (idx >= 0) {
      await _projects.putAt(idx, p);
    } else {
      await _projects.add(p);
    }
  }

  Future<void> delProject(String id) async {
    final idx = _projects.values.toList().indexWhere((p) => p.id == id);
    if (idx >= 0) {
      final tasks = _tasks.values.where((t) => t.projectId == id).toList();
      for (final t in tasks) {
        await delTask(t.id);
      }
      await _projects.deleteAt(idx);
    }
  }

  Future<int> countTasks({String? projectId, bool? isDone}) async {
    var list = _tasks.values.toList();
    if (projectId != null) {
      list = list.where((t) => t.projectId == projectId).toList();
    }
    if (isDone != null) {
      list = list.where((t) => t.isDone == isDone).toList();
    }
    return list.length;
  }

  Stream<BoxEvent> watchTasks() => _tasks.watch();
  Stream<BoxEvent> watchProjects() => _projects.watch();
}

final dbServiceProv = Provider<DbService>((ref) {
  return DbService();
});
