import 'dart:io';
import 'package:test/test.dart';
import 'package:todo_cli/todo_cli.dart';

void main() {
  group('Tests du Gestionnaire de Tâches CLI', () {
    late File tempFile;
    late JsonRepository<Task> repository;
    late TaskService taskService;

    setUp(() {
      tempFile = File('test_tasks_${DateTime.now().microsecondsSinceEpoch}.json');
      repository = JsonRepository<Task>(tempFile.path);
      taskService = TaskService(repository);
    });

    tearDown(() async {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    });

    test('1. Création et héritage de StandardTask et UrgentTask', () {
      final standard = StandardTask(
        id: '1',
        title: 'Acheter du pain',
        priority: TaskPriority.low,
      );

      final urgent = UrgentTask(
        id: '2',
        title: 'Corriger bug critique',
        urgentNote: 'ASAP',
      );

      expect(standard, isA<Task>());
      expect(standard.taskType, equals('standard'));
      expect(standard.priority, equals(TaskPriority.low));

      expect(urgent, isA<Task>());
      expect(urgent.taskType, equals('urgent'));
      expect(urgent.priority, equals(TaskPriority.high));
      expect(urgent.urgentNote, equals('ASAP'));
    });

    test('2. Ajout de tâche et persistance JSON', () async {
      final task = await taskService.addTask(
        title: 'Réviser Dart',
        priority: TaskPriority.medium,
        dueDate: DateTime(2026, 8, 1),
      );

      final tasks = await repository.getAll();
      expect(tasks.length, equals(1));
      expect(tasks.first.id, equals(task.id));
      expect(tasks.first.title, equals('Réviser Dart'));
      expect(tasks.first.priority, equals(TaskPriority.medium));
      expect(tasks.first.dueDate, equals(DateTime(2026, 8, 1)));
    });

    test('3. Marquer une tâche comme terminée', () async {
      final task = await taskService.addTask(
        title: 'Faire les courses',
        priority: TaskPriority.low,
      );

      expect(task.isCompleted, isFalse);

      final updatedTask = await taskService.markTaskAsCompleted(task.id);
      expect(updatedTask.isCompleted, isTrue);

      final reloadedTask = await repository.getById(task.id);
      expect(reloadedTask?.isCompleted, isTrue);
    });

    test('4. Supprimer une tâche', () async {
      final task1 = await taskService.addTask(
        title: 'Tâche 1',
        priority: TaskPriority.low,
      );
      final task2 = await taskService.addTask(
        title: 'Tâche 2',
        priority: TaskPriority.medium,
      );

      expect((await repository.getAll()).length, equals(2));

      await taskService.deleteTask(task1.id);

      final tasks = await repository.getAll();
      expect(tasks.length, equals(1));
      expect(tasks.first.id, equals(task2.id));
    });

    test('5. Tri des tâches par priorité et date', () async {
      await taskService.addTask(
        title: 'Tâche faible',
        priority: TaskPriority.low,
        dueDate: DateTime(2026, 9, 10),
      );
      await taskService.addTask(
        title: 'Tâche urgente',
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 8, 15),
      );
      await taskService.addTask(
        title: 'Tâche moyenne',
        priority: TaskPriority.medium,
        dueDate: DateTime(2026, 8, 1),
      );

      // Tri par priorité
      final sortedByPriority = await taskService.getTasks(sortBy: TaskSortCriterion.priority);
      expect(sortedByPriority[0].priority, equals(TaskPriority.high));
      expect(sortedByPriority[1].priority, equals(TaskPriority.medium));
      expect(sortedByPriority[2].priority, equals(TaskPriority.low));

      // Tri par date
      final sortedByDate = await taskService.getTasks(sortBy: TaskSortCriterion.date);
      expect(sortedByDate[0].dueDate, equals(DateTime(2026, 8, 1)));
      expect(sortedByDate[1].dueDate, equals(DateTime(2026, 8, 15)));
      expect(sortedByDate[2].dueDate, equals(DateTime(2026, 9, 10)));
    });

    test('6. Exception lors d\'une action sur une tâche inexistante', () async {
      expect(
        () async => await taskService.markTaskAsCompleted('invalid_id'),
        throwsA(isA<TaskNotFoundException>()),
      );

      expect(
        () async => await taskService.deleteTask('invalid_id'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('7. Exception lors de la création avec titre vide', () async {
      expect(
        () async => await taskService.addTask(
          title: '   ',
          priority: TaskPriority.low,
        ),
        throwsA(isA<InvalidTaskInputException>()),
      );
    });

    test('8. Parsing des dates courtes (JJ/MM) avec détection d\'année', () {
      final refDate = DateTime(2026, 7, 24);

      // Date aujourd'hui -> même année (2026)
      final dateToday = parseShortDate('24/07', referenceDate: refDate);
      expect(dateToday, equals(DateTime(2026, 7, 24)));

      // Date dans le futur (ex: 25/12) -> même année (2026)
      final dateFuture = parseShortDate('25/12', referenceDate: refDate);
      expect(dateFuture, equals(DateTime(2026, 12, 25)));

      // Date dans le passé (ex: 15/03) -> année suivante (2027)
      final datePast = parseShortDate('15/03', referenceDate: refDate);
      expect(datePast, equals(DateTime(2027, 3, 15)));

      // Entrées invalides
      expect(parseShortDate('31/02', referenceDate: refDate), isNull);
      expect(parseShortDate('abc', referenceDate: refDate), isNull);
      expect(parseShortDate('12/15', referenceDate: refDate), isNull);
    });
  });
}
