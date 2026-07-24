import '../exceptions/task_exceptions.dart';
import '../models/enums.dart';
import '../models/task.dart';
import '../repository/repository.dart';

enum TaskSortCriterion { priority, date, title, status }

class TaskService {
  final Repository<Task> repository;

  TaskService(this.repository);

  Future<Task> addTask({
    required String title,
    required TaskPriority priority,
    DateTime? dueDate,
    bool isUrgent = false,
    String? urgentNote,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw InvalidTaskInputException('Le titre de la tâche ne peut pas être vide.');
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final Task task;

    if (isUrgent || priority == TaskPriority.high) {
      task = UrgentTask(
        id: id,
        title: cleanTitle,
        priority: priority,
        dueDate: dueDate,
        urgentNote: urgentNote,
      );
    } else {
      task = StandardTask(
        id: id,
        title: cleanTitle,
        priority: priority,
        dueDate: dueDate,
      );
    }

    await repository.save(task);
    return task;
  }

  Future<List<Task>> getTasks({TaskSortCriterion sortBy = TaskSortCriterion.priority}) async {
    final tasks = await repository.getAll();

    switch (sortBy) {
      case TaskSortCriterion.priority:
        // Highest priority first (high: 3, medium: 2, low: 1)
        tasks.sort((a, b) => b.priority.level.compareTo(a.priority.level));
        break;
      case TaskSortCriterion.date:
        // Earliest due date first, tasks without due date at the end
        tasks.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case TaskSortCriterion.title:
        tasks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case TaskSortCriterion.status:
        tasks.sort((a, b) {
          if (a.isCompleted == b.isCompleted) return 0;
          return a.isCompleted ? 1 : -1;
        });
        break;
    }

    return tasks;
  }

  Future<Task> markTaskAsCompleted(String id) async {
    final task = await repository.getById(id);
    if (task == null) {
      throw TaskNotFoundException(id);
    }

    task.markCompleted();
    await repository.save(task);
    return task;
  }

  Future<void> deleteTask(String id) async {
    final success = await repository.delete(id);
    if (!success) {
      throw TaskNotFoundException(id);
    }
  }
}
