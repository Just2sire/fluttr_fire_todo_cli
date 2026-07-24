abstract class TaskException implements Exception {
  final String message;

  TaskException(this.message);

  @override
  String toString() => 'TaskException: $message';
}

class TaskNotFoundException extends TaskException {
  final String taskId;

  TaskNotFoundException(this.taskId)
      : super('Aucune tâche trouvée avec l\'ID "$taskId".');
}

class InvalidTaskInputException extends TaskException {
  InvalidTaskInputException(super.message);
}

class StorageException extends TaskException {
  StorageException(super.message);
}
