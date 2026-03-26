import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/task.dart';
import '../models/task_status.dart';
import '../exceptions/task_dependency_exception.dart';

class TaskRepository {
  static Isar? _isar;

  static Isar get isar {
    if (_isar == null) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _isar!;
  }

  /// Initialize the Isar database
  static Future<void> init() async {
    if (_isar != null) return; // Already initialized

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [TaskSchema], // Just TaskSchema!
      directory: dir.path,
    );
  }

  /// Create a new task with simulated network delay
  Future<void> createTask(Task task) async {
    // Simulate network request delay as per assessment requirements
    await Future.delayed(const Duration(seconds: 2));

    await isar.writeTxn(() async {
      await isar.tasks.put(task);
      await task.blockedBy.save();
    });
  }

  /// Update an existing task with simulated network delay
  Future<void> updateTask(Task task) async {
    // Simulate network request delay as per assessment requirements
    await Future.delayed(const Duration(seconds: 2));

    await isar.writeTxn(() async {
      await isar.tasks.put(task);
      await task.blockedBy.save();
    });
  }

  /// Get all tasks including their blockedBy links, sorted by sortIndex
  Future<List<Task>> getAllTasks() async {
    final tasks = await isar.tasks.where().sortBySortIndex().findAll();

    // Load the blockedBy links for all tasks
    for (final task in tasks) {
      await task.blockedBy.load();
    }

    return tasks;
  }

  /// Get all tasks as a stream including their blockedBy links, sorted by sortIndex
  Stream<List<Task>> watchAllTasks() async* {
    await for (final tasks in isar.tasks.where().sortBySortIndex().watch(
      fireImmediately: true,
    )) {
      // Load the blockedBy links for all tasks
      for (final task in tasks) {
        await task.blockedBy.load();
      }
      yield tasks;
    }
  }

  /// Delete a task with dependency checking
  Future<void> deleteTask(int id) async {
    // Check if any other task's blockedBy link points to this task
    final dependentTasks = await isar.tasks
        .filter()
        .blockedBy((q) => q.idEqualTo(id))
        .findAll();

    if (dependentTasks.isNotEmpty) {
      throw const TaskDependencyException(
        "Cannot delete: another task depends on this.",
      );
    }

    // No dependencies found, proceed with deletion
    await isar.writeTxn(() async {
      final success = await isar.tasks.delete(id);
      if (!success) {
        throw Exception('Task with id $id not found');
      }
    });
  }

  /// Get a single task by ID
  Future<Task?> getTaskById(int id) async {
    final task = await isar.tasks.get(id);
    if (task != null) {
      await task.blockedBy.load();
    }
    return task;
  }

  /// Get tasks by status
  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    final tasks = await isar.tasks.filter().statusEqualTo(status).findAll();

    // Load the blockedBy links for all tasks
    for (final task in tasks) {
      await task.blockedBy.load();
    }

    return tasks;
  }

  /// Update the sort order of tasks in a single batch transaction
  Future<void> updateTaskOrder(List<Task> tasks) async {
    await isar.writeTxn(() async {
      // Update each task's sortIndex to match its position in the list
      for (int i = 0; i < tasks.length; i++) {
        tasks[i].sortIndex = i;
      }

      // Batch update all tasks
      await isar.tasks.putAll(tasks);

      // Save any blockedBy relationships
      for (final task in tasks) {
        await task.blockedBy.save();
      }
    });
  }

  /// Close the database connection
  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
