import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task.dart';
import '../../models/project.dart';
import '../local/db.dart';

const _baseUrl = 'https://taskflow.arseni-lab.com';
const _apiKey = '---API---';

class SyncService {
  final Dio _dio;
  final DbService _db;

  SyncService(this._dio, this._db);

  Future<SyncResult> sync() async {
    try {
      final tasks = await _db.getTasks();
      final projects = await _db.getProjects();

      final tasksJson = tasks.map((t) => _taskToJson(t)).toList();
      final projectsJson = projects.map((p) => _projectToJson(p)).toList();

      final response = await _dio.post(
        '$_baseUrl/api/sync',
        options: Options(
          headers: {'X-API-Key': _apiKey},
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
        data: {
          'last_sync': null,
          'tasks': tasksJson,
          'projects': projectsJson,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        int projectsCount = 0;
        int tasksCount = 0;

        for (final p in data['projects'] ?? []) {
          if (p['deleted'] == true) {
            await _db.delProject(p['id']);
          } else {
            await _db.saveProject(_projectFromJson(p));
            projectsCount++;
          }
        }

        for (final t in data['tasks'] ?? []) {
          if (t['deleted'] == true) {
            await _db.delTask(t['id']);
          } else {
            await _db.saveTask(_taskFromJson(t));
            tasksCount++;
          }
        }

        return SyncResult.success(
          message: 'Synced: $tasksCount tasks, $projectsCount projects',
        );
      } else {
        return SyncResult.error('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return SyncResult.error(
          'Server unavailable. Contact admin to start the container.',
        );
      }
      return SyncResult.error('Network error: ${e.message}');
    } catch (e) {
      return SyncResult.error('Error: $e');
    }
  }

  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get(
        '$_baseUrl/health',
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> _taskToJson(Task t) => {
        'id': t.id,
        'title': t.title,
        'description': t.desc,
        'priority': t.priority,
        'due_date': t.dueDate?.toIso8601String(),
        'project_id': t.projectId,
        'file_name': t.fileName,
        'is_done': t.isDone,
        'created_at': t.createdAt.toIso8601String(),
        'updated_at': t.updatedAt?.toIso8601String(),
        'deleted': false,
      };

  Map<String, dynamic> _projectToJson(Project p) => {
        'id': p.id,
        'name': p.name,
        'description': p.desc,
        'color': p.color,
        'created_at': p.createdAt.toIso8601String(),
        'updated_at': p.updatedAt?.toIso8601String(),
        'deleted': false,
      };

  Task _taskFromJson(Map<String, dynamic> json) {
    final t = Task()
      ..id = json['id']
      ..title = json['title']
      ..desc = json['description']
      ..priority = json['priority'] ?? 0
      ..dueDate = json['due_date'] != null ? DateTime.parse(json['due_date']) : null
      ..projectId = json['project_id']
      ..fileName = json['file_name']
      ..isDone = json['is_done'] ?? false
      ..createdAt = DateTime.parse(json['created_at'])
      ..updatedAt = json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null;
    return t;
  }

  Project _projectFromJson(Map<String, dynamic> json) {
    final p = Project()
      ..id = json['id']
      ..name = json['name']
      ..desc = json['description']
      ..color = json['color']
      ..createdAt = DateTime.parse(json['created_at'])
      ..updatedAt = json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null;
    return p;
  }
}

class SyncResult {
  final bool isSuccess;
  final String message;

  SyncResult.success({required this.message}) : isSuccess = true;
  SyncResult.error(this.message) : isSuccess = false;
}

final syncServiceProv = Provider<SyncService>((ref) {
  final dio = Dio();
  final db = ref.read(dbServiceProv);
  return SyncService(dio, db);
});
