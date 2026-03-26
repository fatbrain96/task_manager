class TaskDependencyException implements Exception {
  final String message;

  const TaskDependencyException(this.message);

  @override
  String toString() => 'TaskDependencyException: $message';
}
