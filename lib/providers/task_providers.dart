import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../models/task_status.dart';
import '../repositories/task_repository.dart';

// Repository provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

// Task list notifier
class TaskNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    return await ref.read(taskRepositoryProvider).getAllTasks();
  }

  Future<void> refreshTasks() async {
    state = const AsyncValue.loading();
    try {
      final tasks = await ref.read(taskRepositoryProvider).getAllTasks();
      state = AsyncValue.data(tasks);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> createTask(Task task) async {
    try {
      await ref.read(taskRepositoryProvider).createTask(task);
      await refreshTasks();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await ref.read(taskRepositoryProvider).updateTask(task);
      await refreshTasks();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await ref.read(taskRepositoryProvider).deleteTask(id);
      await refreshTasks();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    final currentState = state;
    if (!currentState.hasValue) return;

    final tasks = List<Task>.from(currentState.value!);

    // Crucial Flutter Logic: If oldIndex < newIndex, decrement newIndex by 1
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    // Remove the task from oldIndex and insert it at newIndex
    final task = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, task);

    // Update the state immediately for smooth UI
    state = AsyncValue.data(tasks);

    try {
      // Persist the new order to Isar
      await ref.read(taskRepositoryProvider).updateTaskOrder(tasks);
    } catch (error, stackTrace) {
      // If persistence fails, revert to previous state and show error
      state = currentState;
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

// Task list provider
final taskListProvider = AsyncNotifierProvider<TaskNotifier, List<Task>>(() {
  return TaskNotifier();
});

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Status filter provider (nullable to show all tasks)
final statusFilterProvider = StateProvider<TaskStatus?>((ref) => null);

// Filtered tasks provider
final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(taskListProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(statusFilterProvider);

  return tasksAsync.when(
    data: (tasks) {
      List<Task> filteredTasks = tasks;

      // Apply search filter
      if (searchQuery.isNotEmpty) {
        filteredTasks = filteredTasks.where((task) {
          return task.title.toLowerCase().contains(searchQuery) ||
              task.description.toLowerCase().contains(searchQuery);
        }).toList();
      }

      // Apply status filter
      if (statusFilter != null) {
        filteredTasks = filteredTasks.where((task) {
          return task.status == statusFilter;
        }).toList();
      }

      return AsyncValue.data(filteredTasks);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
  );
});
