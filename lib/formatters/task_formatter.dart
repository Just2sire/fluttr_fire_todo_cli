import '../models/interfaces.dart';
import '../models/task.dart';

class ConsoleTaskFormatter implements TaskFormatter {
  @override
  String formatTask(dynamic task) {
    if (task is! Task) {
      return task.toString();
    }

    final status = task.isCompleted ? '[✓] Terminée' : '[ ] En attente';
    final priorityStr = 'Priorité: ${task.priority.label}';
    final dueDateStr = task.dueDate != null
        ? ' | Échéance: ${_formatDate(task.dueDate!)}'
        : '';
    final typeBadge = task is UrgentTask ? ' 🔥 [URGENT]' : '';

    return 'ID: ${task.id} | $status | ${task.title}$typeBadge ($priorityStr$dueDateStr)';
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year;
    return '$day/$month/$year';
  }
}
