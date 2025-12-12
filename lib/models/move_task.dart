class MoveTask {
  final String id;
  final String title;
  final DateTime dueDate;
  final String status;
  final DateTime? reminder;

  MoveTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.status,
    this.reminder,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dueDate': dueDate.millisecondsSinceEpoch,
      'status': status,
      'reminder': reminder?.millisecondsSinceEpoch,
    };
  }

  factory MoveTask.fromJson(Map<String, dynamic> json) {
    return MoveTask(
      id: json['id'],
      title: json['title'],
      dueDate: DateTime.fromMillisecondsSinceEpoch(json['dueDate']),
      status: json['status'],
      reminder: json['reminder'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['reminder'])
          : null,
    );
  }
}

