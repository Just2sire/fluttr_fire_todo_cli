import 'dart:io';
import 'package:todo_cli/todo_cli.dart';

Future<void> main(List<String> arguments) async {
  final repository = JsonRepository<Task>('tasks.json');
  final taskService = TaskService(repository);
  final formatter = ConsoleTaskFormatter();

  print('========================================');
  print('    GESTIONNAIRE DE TÂCHES CLI (DART)   ');
  print('========================================\n');

  bool running = true;

  while (running) {
    _printMenu();
    stdout.write('Choisissez une option (1-5) : ');
    final choice = stdin.readLineSync()?.trim();

    print('');
    switch (choice) {
      case '1':
        await _handleAddTask(taskService);
        break;
      case '2':
        await _handleListTasks(taskService, formatter);
        break;
      case '3':
        await _handleCompleteTask(taskService);
        break;
      case '4':
        await _handleDeleteTask(taskService);
        break;
      case '5':
        print('Au revoir !');
        running = false;
        break;
      default:
        print('Option invalide. Veuillez réessayer.\n');
    }
  }
}

void _printMenu() {
  print('--- MENU PRINCIPAL ---');
  print('1. Ajouter une tâche');
  print('2. Lister les tâches');
  print('3. Marquer une tâche comme terminée');
  print('4. Supprimer une tâche');
  print('5. Quitter');
}

Future<void> _handleAddTask(TaskService taskService) async {
  stdout.write('Titre de la tâche : ');
  final title = stdin.readLineSync() ?? '';

  stdout.write('Priorité (1: Faible, 2: Moyen, 3: Élevé) [défaut: 1] : ');
  final priorityInput = stdin.readLineSync() ?? '1';
  final priority = TaskPriority.fromString(priorityInput);

  stdout.write('Date limite (JJ/MM, optionnel) : ');
  final dateInput = stdin.readLineSync()?.trim();
  DateTime? dueDate;
  if (dateInput != null && dateInput.isNotEmpty) {
    dueDate = parseShortDate(dateInput);
    if (dueDate == null) {
      try {
        dueDate = DateTime.parse(dateInput);
      } catch (_) {
        print('⚠️ Format de date invalide (JJ/MM attendu). Date ignorée.');
      }
    }
  }

  stdout.write('Tâche urgente ? (o/N) : ');
  final urgentInput = stdin.readLineSync()?.trim().toLowerCase();
  final isUrgent = urgentInput == 'o' || urgentInput == 'oui' || urgentInput == 'y';

  String? urgentNote;
  if (isUrgent) {
    stdout.write('Note d\'urgence (optionnel) : ');
    urgentNote = stdin.readLineSync()?.trim();
  }

  try {
    final task = await taskService.addTask(
      title: title,
      priority: priority,
      dueDate: dueDate,
      isUrgent: isUrgent,
      urgentNote: urgentNote,
    );
    print('✅ Tâche ajoutée avec succès ! (ID: ${task.id})\n');
  } on TaskException catch (e) {
    print('❌ Erreur : ${e.message}\n');
  } catch (e) {
    print('❌ Erreur inattendue : $e\n');
  }
}

Future<void> _handleListTasks(
    TaskService taskService, ConsoleTaskFormatter formatter) async {
  print('Option de tri :');
  print('  1. Par priorité (Élevée -> Faible)');
  print('  2. Par date limite');
  print('  3. Par titre');
  stdout.write('Choix du tri [défaut: 1] : ');
  final sortChoice = stdin.readLineSync()?.trim();

  TaskSortCriterion sortBy = TaskSortCriterion.priority;
  if (sortChoice == '2') {
    sortBy = TaskSortCriterion.date;
  } else if (sortChoice == '3') {
    sortBy = TaskSortCriterion.title;
  }

  try {
    final tasks = await taskService.getTasks(sortBy: sortBy);
    if (tasks.isEmpty) {
      print('Aucune tâche enregistrée.\n');
      return;
    }

    print('\n--- LISTE DES TÂCHES ---');
    for (var i = 0; i < tasks.length; i++) {
      print('${i + 1}. ${formatter.formatTask(tasks[i])}');
    }
    print('');
  } on TaskException catch (e) {
    print('❌ Erreur : ${e.message}\n');
  }
}

Future<void> _handleCompleteTask(TaskService taskService) async {
  stdout.write('ID de la tâche à marquer comme terminée : ');
  final id = stdin.readLineSync()?.trim();
  if (id == null || id.isEmpty) {
    print('❌ L\'ID ne peut pas être vide.\n');
    return;
  }

  try {
    final task = await taskService.markTaskAsCompleted(id);
    print('✅ La tâche "${task.title}" a été marquée comme terminée !\n');
  } on TaskException catch (e) {
    print('❌ ${e.message}\n');
  }
}

Future<void> _handleDeleteTask(TaskService taskService) async {
  stdout.write('ID de la tâche à supprimer : ');
  final id = stdin.readLineSync()?.trim();
  if (id == null || id.isEmpty) {
    print('❌ L\'ID ne peut pas être vide.\n');
    return;
  }

  try {
    await taskService.deleteTask(id);
    print('🗑️ Tâche supprimée avec succès !\n');
  } on TaskException catch (e) {
    print('❌ ${e.message}\n');
  }
}
