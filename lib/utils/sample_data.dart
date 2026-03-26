import '../models/task.dart';
import '../models/task_status.dart';

class SampleData {
  static List<Task> getSampleTasks() {
    final now = DateTime.now();

    return [
      Task(
        id: 1,
        title: 'Setup Development Environment',
        description: 'Install Flutter, Dart, and configure IDE for the project',
        dueDate: now.add(const Duration(days: 1)),
        status: TaskStatus.done,
      ),
      Task(
        id: 2,
        title: 'Design Database Schema',
        description:
            'Create Isar models and define relationships between entities',
        dueDate: now.add(const Duration(days: 2)),
        status: TaskStatus.done,
      ),
      Task(
        id: 3,
        title: 'Implement Task Repository',
        description:
            'Build CRUD operations with business logic for task management',
        dueDate: now.add(const Duration(days: 3)),
        status: TaskStatus.inProgress,
      ),
      Task(
        id: 4,
        title: 'Build User Interface',
        description:
            'Create screens for task listing, creation, and editing with modern Material 3 design',
        dueDate: now.add(const Duration(days: 5)),
        status: TaskStatus.todo,
      ),
    ];
  }
}
