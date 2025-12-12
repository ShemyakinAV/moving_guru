import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/move_task.dart';

class MoveTaskService {
  static const String _tasksKey = 'move_tasks';
  static const String _movingDateKey = 'moving_date';

  Future<List<MoveTask>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getStringList(_tasksKey) ?? [];
    
    return tasksJson
        .map((json) => MoveTask.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addTask(MoveTask task) async {
    final tasks = await getTasks();
    tasks.add(task);
    await _saveTasks(tasks);
  }

  Future<void> updateTask(MoveTask task) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      await _saveTasks(tasks);
    }
  }

  Future<void> deleteTask(String id) async {
    final tasks = await getTasks();
    tasks.removeWhere((task) => task.id == id);
    await _saveTasks(tasks);
  }

  Future<void> _saveTasks(List<MoveTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = tasks
        .map((task) => jsonEncode(task.toJson()))
        .toList();
    await prefs.setStringList(_tasksKey, tasksJson);
  }

  Future<DateTime?> getMovingDate() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_movingDateKey);
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  Future<void> setMovingDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_movingDateKey, date.millisecondsSinceEpoch);
  }
}

