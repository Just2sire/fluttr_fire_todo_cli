import 'enums.dart';
import 'interfaces.dart';

abstract class Task implements Identifiable, JsonSerializable {
  @override
  final String id;
  final String title;
  final TaskPriority priority;
  final DateTime? dueDate;
  bool isCompleted;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get taskType;

  void markCompleted() {
    isCompleted = true;
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'taskType': taskType,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['taskType'] as String? ?? 'standard';
    if (type == 'urgent') {
      return UrgentTask.fromJson(json);
    }
    return StandardTask.fromJson(json);
  }
}

class StandardTask extends Task {
  StandardTask({
    required super.id,
    required super.title,
    required super.priority,
    super.dueDate,
    super.isCompleted,
    super.createdAt,
  });

  @override
  String get taskType => 'standard';

  factory StandardTask.fromJson(Map<String, dynamic> json) {
    return StandardTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.low,
      ),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}

class UrgentTask extends Task {
  final String? urgentNote;

  UrgentTask({
    required super.id,
    required super.title,
    super.priority = TaskPriority.high,
    super.dueDate,
    super.isCompleted,
    super.createdAt,
    this.urgentNote,
  });

  @override
  String get taskType => 'urgent';

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    if (urgentNote != null) {
      map['urgentNote'] = urgentNote;
    }
    return map;
  }

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.high,
      ),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      urgentNote: json['urgentNote'] as String?,
    );
  }
}
