import 'dart:convert';
import 'dart:io';
import '../exceptions/task_exceptions.dart';
import '../models/interfaces.dart';
import '../models/task.dart';

abstract interface class Repository<T extends Identifiable> {
  Future<List<T>> getAll();
  Future<T?> getById(String id);
  Future<void> save(T item);
  Future<void> saveAll(List<T> items);
  Future<bool> delete(String id);
}

class JsonRepository<T extends Task> implements Repository<T> {
  final File file;

  JsonRepository(String filePath) : file = File(filePath);

  @override
  Future<List<T>> getAll() async {
    if (!await file.exists()) {
      return [];
    }

    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) return [];
      final List<dynamic> jsonList = jsonDecode(content);
      return jsonList
          .map((json) => Task.fromJson(json as Map<String, dynamic>) as T)
          .toList();
    } catch (e) {
      throw StorageException('Erreur lors de la lecture des données: $e');
    }
  }

  @override
  Future<T?> getById(String id) async {
    final items = await getAll();
    try {
      return items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(T item) async {
    final items = await getAll();
    final index = items.indexWhere((element) => element.id == item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.add(item);
    }
    await saveAll(items);
  }

  @override
  Future<void> saveAll(List<T> items) async {
    try {
      final parentDir = file.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }
      final jsonList = items.map((item) => item.toJson()).toList();
      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonList);
      await file.writeAsString(jsonString);
    } catch (e) {
      throw StorageException('Erreur lors de la sauvegarde: $e');
    }
  }

  @override
  Future<bool> delete(String id) async {
    final items = await getAll();
    final initialCount = items.length;
    items.removeWhere((item) => item.id == id);
    if (items.length < initialCount) {
      await saveAll(items);
      return true;
    }
    return false;
  }
}
