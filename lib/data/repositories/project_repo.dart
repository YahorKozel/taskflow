import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/project.dart';
import '../sources/local/db.dart';

final projectRepoProv = Provider<ProjectRepo>((ref) {
  return ProjectRepo(ref.read(dbServiceProv));
});

class ProjectRepo {
  final DbService _db;
  final _uuid = const Uuid();

  ProjectRepo(this._db);

  Future<List<Project>> getAll() => _db.getProjects();

  Future<Project?> getById(String id) => _db.getProject(id);

  Future<Project> create({
    required String name,
    String? desc,
    int color = 0xFF6366F1,
  }) async {
    final p = Project.create(
      id: _uuid.v4(),
      name: name,
      desc: desc,
      color: color,
    );
    await _db.saveProject(p);
    return p;
  }

  Future<Project> update(Project p) async {
    final updated = p.copyWith();
    await _db.saveProject(updated);
    return updated;
  }

  Future<void> del(String id) => _db.delProject(id);

  Stream<void> watch() => _db.watchProjects();
}
