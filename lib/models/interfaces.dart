abstract interface class Identifiable {
  String get id;
}

abstract interface class JsonSerializable {
  Map<String, dynamic> toJson();
}

abstract interface class TaskFormatter {
  String formatTask(dynamic task);
}