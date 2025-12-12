class Checklist {
  final String id;
  final String title;
  final List<ChecklistTask> tasks;
  final bool isBuiltIn;

  Checklist({
    required this.id,
    required this.title,
    required this.tasks,
    required this.isBuiltIn,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'isBuiltIn': isBuiltIn,
    };
  }

  factory Checklist.fromJson(Map<String, dynamic> json) {
    return Checklist(
      id: json['id'],
      title: json['title'],
      tasks: (json['tasks'] as List)
          .map((taskJson) => ChecklistTask.fromJson(taskJson))
          .toList(),
      isBuiltIn: json['isBuiltIn'] ?? false,
    );
  }
}

class ChecklistTask {
  final String title;
  final bool isCompleted;

  ChecklistTask({
    required this.title,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory ChecklistTask.fromJson(Map<String, dynamic> json) {
    return ChecklistTask(
      title: json['title'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}

