import 'package:isar/isar.dart';
import 'task_status.dart';

part 'task.g.dart';

@Collection()
class Task {
  Id id = Isar.autoIncrement;

  late String title;

  late String description;

  late DateTime dueDate;

  @Enumerated(EnumType.name)
  late TaskStatus status;

  int sortIndex = 0;

  final blockedBy = IsarLink<Task>();

  Task({
    this.id = Isar.autoIncrement,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.sortIndex = 0,
  });
}
