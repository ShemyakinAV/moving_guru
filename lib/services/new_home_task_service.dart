import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/new_home_task.dart';

class NewHomeTaskService {
  static const String _tasksKey = 'new_home_tasks';
  static const String _addressKey = 'new_home_address';
  static const String _notesKey = 'new_home_notes';

  Future<List<NewHomeTask>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getStringList(_tasksKey) ?? [];
    
    List<NewHomeTask> tasks = tasksJson
        .map((json) => NewHomeTask.fromJson(jsonDecode(json)))
        .toList();

    if (tasks.isEmpty) {
      tasks = _getDefaultTasks();
      await _saveTasks(tasks);
    }

    return tasks;
  }

  Future<void> addTask(NewHomeTask task) async {
    final tasks = await getTasks();
    tasks.add(task);
    await _saveTasks(tasks);
  }

  Future<void> updateTask(NewHomeTask task) async {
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

  Future<void> _saveTasks(List<NewHomeTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = tasks
        .map((task) => jsonEncode(task.toJson()))
        .toList();
    await prefs.setStringList(_tasksKey, tasksJson);
  }

  Future<String> getNewHomeAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_addressKey) ?? '';
  }

  Future<void> setNewHomeAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_addressKey, address);
  }

  Future<String> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_notesKey) ?? '';
  }

  Future<void> setNotes(String notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, notes);
  }

  List<NewHomeTask> _getDefaultTasks() {
    return [
      NewHomeTask(
        id: 'check_utilities',
        title: 'Check utility meters',
        isCompleted: false,
      ),
      NewHomeTask(
        id: 'unpack_boxes',
        title: 'Unpack boxes by room',
        isCompleted: false,
      ),
      NewHomeTask(
        id: 'connect_appliances',
        title: 'Connect essential appliances',
        isCompleted: false,
      ),
      NewHomeTask(
        id: 'setup_beds',
        title: 'Set up beds and sleeping areas',
        isCompleted: false,
      ),
      NewHomeTask(
        id: 'clean_areas',
        title: 'Clean kitchen and bathrooms',
        isCompleted: false,
      ),
      NewHomeTask(
        id: 'check_locks',
        title: 'Check and secure locks',
        isCompleted: false,
      ),
      NewHomeTask(
        id: 'update_address',
        title: 'Update your new address',
        isCompleted: false,
      ),
    ];
  }
}

