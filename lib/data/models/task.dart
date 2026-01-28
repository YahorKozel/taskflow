import 'package:hive_flutter/hive_flutter.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  String? desc;

  @HiveField(3)
  late int priority;

  @HiveField(4)
  DateTime? dueDate;

  @HiveField(5)
  String? projectId;

  @HiveField(6)
  String? filePath;

  @HiveField(7)
  String? fileName;

  @HiveField(8)
  late bool isDone;

  @HiveField(9)
  late DateTime createdAt;

  @HiveField(10)
  DateTime? updatedAt;

  Task();

  Task.create({
    required this.id,
    required this.title,
    this.desc,
    this.priority = 0,
    this.dueDate,
    this.projectId,
    this.filePath,
    this.fileName,
    this.isDone = false,
  }) : createdAt = DateTime.now();

  Task copyWith({
    String? title,
    Object? desc = _sentinel,
    int? priority,
    Object? dueDate = _sentinel,
    Object? projectId = _sentinel,
    Object? filePath = _sentinel,
    Object? fileName = _sentinel,
    bool? isDone,
  }) {
    final t = Task()
      ..id = id
      ..title = title ?? this.title
      ..desc = desc == _sentinel ? this.desc : desc as String?
      ..priority = priority ?? this.priority
      ..dueDate = dueDate == _sentinel ? this.dueDate : dueDate as DateTime?
      ..projectId = projectId == _sentinel ? this.projectId : projectId as String?
      ..filePath = filePath == _sentinel ? this.filePath : filePath as String?
      ..fileName = fileName == _sentinel ? this.fileName : fileName as String?
      ..isDone = isDone ?? this.isDone
      ..createdAt = createdAt
      ..updatedAt = DateTime.now();
    return t;
  }
}

const _sentinel = Object();

enum Priority {
  low(0),
  medium(1),
  high(2),
  critical(3);

  final int val;
  const Priority(this.val);

  static Priority fromVal(int v) {
    return Priority.values.firstWhere(
      (e) => e.val == v,
      orElse: () => Priority.low,
    );
  }
}
