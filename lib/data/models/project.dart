import 'package:hive_flutter/hive_flutter.dart';

part 'project.g.dart';

@HiveType(typeId: 1)
class Project extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? desc;

  @HiveField(3)
  late int color;

  @HiveField(4)
  late DateTime createdAt;

  @HiveField(5)
  DateTime? updatedAt;

  Project();

  Project.create({
    required this.id,
    required this.name,
    this.desc,
    this.color = 0xFF6366F1,
  }) : createdAt = DateTime.now();

  Project copyWith({
    String? name,
    Object? desc = _sentinel,
    int? color,
  }) {
    final p = Project()
      ..id = id
      ..name = name ?? this.name
      ..desc = desc == _sentinel ? this.desc : desc as String?
      ..color = color ?? this.color
      ..createdAt = createdAt
      ..updatedAt = DateTime.now();
    return p;
  }
}

const _sentinel = Object();
