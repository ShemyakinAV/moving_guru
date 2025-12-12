class NewHomeTask {
  final String id;
  final String title;
  final bool isCompleted;

  NewHomeTask({
    required this.id,
    required this.title,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory NewHomeTask.fromJson(Map<String, dynamic> json) {
    return NewHomeTask(
      id: json['id'],
      title: json['title'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}

