import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../sources/local/db.dart';

final taskRepoProv = Provider<TaskRepo>((ref) {
  return TaskRepo(ref.read(dbServiceProv));
});

class TaskRepo {
  final DbService _db;
  final _uuid = const Uuid();

  TaskRepo(this._db);

  Future<List<Task>> getAll({String? projectId, bool? isDone}) {
    return _db.getTasks(projectId: projectId, isDone: isDone);
  }

  Future<Task?> getById(String id) => _db.getTask(id);

  Future<Task> create({
    required String title,
    String? desc,
    int priority = 0,
    DateTime? dueDate,
    String? projectId,
    String? filePath,
    String? fileName,
  }) async {
    final t = Task.create(
      id: _uuid.v4(),
      title: title,
      desc: desc,
      priority: priority,
      dueDate: dueDate,
      projectId: projectId,
      filePath: filePath,
      fileName: fileName,
    );
    await _db.saveTask(t);
    return t;
  }

  Future<Task> update(Task t) async {
    final updated = t.copyWith();
    await _db.saveTask(updated);
    return updated;
  }

  Future<void> toggle(Task t) async {
    final updated = t.copyWith(isDone: !t.isDone);
    await _db.saveTask(updated);
  }

  Future<void> del(String id) => _db.delTask(id);

  Future<int> count({String? projectId, bool? isDone}) {
    return _db.countTasks(projectId: projectId, isDone: isDone);
  }

  Stream<void> watch() => _db.watchTasks();
}
