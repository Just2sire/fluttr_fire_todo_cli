enum TaskPriority {
  low('Faible', 1),
  medium('Moyen', 2),
  high('Élevé', 3);

  final String label;
  final int level;

  const TaskPriority(this.label, this.level);

  static TaskPriority fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'high':
      case 'eleve':
      case 'élevé':
      case 'h':
      case '3':
        return TaskPriority.high;
      case 'medium':
      case 'moyen':
      case 'm':
      case '2':
        return TaskPriority.medium;
      case 'low':
      case 'faible':
      case 'l':
      case '1':
      default:
        return TaskPriority.low;
    }
  }
}
