enum AchievementType {
  boxesPacked,
  tasksCompleted,
  checklistsFinished,
  voiceNotesCreated,
  budgetTracked,
  streakDays,
  firstBox,
  firstTask,
  firstChecklist,
  budgetPlanner,
  voiceRecorder,
  perfectWeek,
  movingMaster
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final AchievementType type;
  final String icon;
  final int requiredValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final int currentProgress;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.icon,
    required this.requiredValue,
    this.isUnlocked = false,
    this.unlockedAt,
    this.currentProgress = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.index,
      'icon': icon,
      'requiredValue': requiredValue,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.millisecondsSinceEpoch,
      'currentProgress': currentProgress,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: AchievementType.values[json['type']],
      icon: json['icon'],
      requiredValue: json['requiredValue'],
      isUnlocked: json['isUnlocked'] ?? false,
      unlockedAt: json['unlockedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['unlockedAt'])
          : null,
      currentProgress: json['currentProgress'] ?? 0,
    );
  }

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    AchievementType? type,
    String? icon,
    int? requiredValue,
    bool? isUnlocked,
    DateTime? unlockedAt,
    int? currentProgress,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      requiredValue: requiredValue ?? this.requiredValue,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      currentProgress: currentProgress ?? this.currentProgress,
    );
  }

  double get progressPercentage {
    if (requiredValue == 0) return 0.0;
    return (currentProgress / requiredValue).clamp(0.0, 1.0);
  }
}

