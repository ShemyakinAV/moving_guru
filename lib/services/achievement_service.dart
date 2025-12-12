import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement.dart';

class AchievementService {
  static const String _key = 'achievements';

  Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = prefs.getStringList(_key) ?? [];
    
    List<Achievement> achievements = achievementsJson
        .map((json) => Achievement.fromJson(jsonDecode(json)))
        .toList();

    if (achievements.isEmpty) {
      achievements = _getDefaultAchievements();
      await _saveAchievements(achievements);
    }

    return achievements;
  }

  Future<void> updateAchievement(Achievement achievement) async {
    final achievements = await getAchievements();
    final index = achievements.indexWhere((a) => a.id == achievement.id);
    if (index != -1) {
      achievements[index] = achievement;
      await _saveAchievements(achievements);
    }
  }

  Future<void> _saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = achievements
        .map((achievement) => jsonEncode(achievement.toJson()))
        .toList();
    await prefs.setStringList(_key, achievementsJson);
  }

  // Проверка и обновление достижений
  Future<void> checkAndUpdateAchievements({
    int? boxesPacked,
    int? tasksCompleted,
    int? checklistsFinished,
    int? voiceNotesCreated,
    int? budgetItemsTracked,
    int? streakDays,
  }) async {
    final achievements = await getAchievements();
    bool hasUpdates = false;

    for (int i = 0; i < achievements.length; i++) {
      final achievement = achievements[i];
      int newProgress = achievement.currentProgress;

      switch (achievement.type) {
        case AchievementType.boxesPacked:
          if (boxesPacked != null) newProgress = boxesPacked;
          break;
        case AchievementType.tasksCompleted:
          if (tasksCompleted != null) newProgress = tasksCompleted;
          break;
        case AchievementType.checklistsFinished:
          if (checklistsFinished != null) newProgress = checklistsFinished;
          break;
        case AchievementType.voiceNotesCreated:
          if (voiceNotesCreated != null) newProgress = voiceNotesCreated;
          break;
        case AchievementType.budgetTracked:
          if (budgetItemsTracked != null) newProgress = budgetItemsTracked;
          break;
        case AchievementType.streakDays:
          if (streakDays != null) newProgress = streakDays;
          break;
        default:
          break;
      }

      if (newProgress != achievement.currentProgress) {
        final updatedAchievement = achievement.copyWith(
          currentProgress: newProgress,
          isUnlocked: newProgress >= achievement.requiredValue,
          unlockedAt: newProgress >= achievement.requiredValue && !achievement.isUnlocked
              ? DateTime.now()
              : achievement.unlockedAt,
        );
        
        achievements[i] = updatedAchievement;
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      await _saveAchievements(achievements);
    }
  }

  List<Achievement> _getDefaultAchievements() {
    return [
      Achievement(
        id: 'first_box',
        title: 'Первая коробка',
        description: 'Создайте свою первую коробку',
        type: AchievementType.firstBox,
        icon: '📦',
        requiredValue: 1,
      ),
      Achievement(
        id: 'first_task',
        title: 'Первая задача',
        description: 'Создайте свою первую задачу',
        type: AchievementType.firstTask,
        icon: '✅',
        requiredValue: 1,
      ),
      Achievement(
        id: 'first_checklist',
        title: 'Первый чек-лист',
        description: 'Завершите свой первый чек-лист',
        type: AchievementType.firstChecklist,
        icon: '📋',
        requiredValue: 1,
      ),
      Achievement(
        id: 'boxes_packed_5',
        title: 'Упаковщик',
        description: 'Упакуйте 5 коробок',
        type: AchievementType.boxesPacked,
        icon: '📦',
        requiredValue: 5,
      ),
      Achievement(
        id: 'boxes_packed_10',
        title: 'Мастер упаковки',
        description: 'Упакуйте 10 коробок',
        type: AchievementType.boxesPacked,
        icon: '📦',
        requiredValue: 10,
      ),
      Achievement(
        id: 'tasks_completed_5',
        title: 'Выполнитель',
        description: 'Выполните 5 задач',
        type: AchievementType.tasksCompleted,
        icon: '✅',
        requiredValue: 5,
      ),
      Achievement(
        id: 'tasks_completed_15',
        title: 'Организатор',
        description: 'Выполните 15 задач',
        type: AchievementType.tasksCompleted,
        icon: '✅',
        requiredValue: 15,
      ),
      Achievement(
        id: 'checklists_finished_3',
        title: 'Систематик',
        description: 'Завершите 3 чек-листа',
        type: AchievementType.checklistsFinished,
        icon: '📋',
        requiredValue: 3,
      ),
      Achievement(
        id: 'voice_recorder',
        title: 'Голосовой помощник',
        description: 'Создайте 3 голосовые заметки',
        type: AchievementType.voiceNotesCreated,
        icon: '🎤',
        requiredValue: 3,
      ),
      Achievement(
        id: 'budget_planner',
        title: 'Финансист',
        description: 'Отследите 5 статей бюджета',
        type: AchievementType.budgetTracked,
        icon: '💰',
        requiredValue: 5,
      ),
      Achievement(
        id: 'perfect_week',
        title: 'Идеальная неделя',
        description: 'Выполняйте задачи 7 дней подряд',
        type: AchievementType.streakDays,
        icon: '🔥',
        requiredValue: 7,
      ),
      Achievement(
        id: 'moving_master',
        title: 'Мастер переезда',
        description: 'Получите все основные достижения',
        type: AchievementType.movingMaster,
        icon: '🏆',
        requiredValue: 1,
      ),
    ];
  }

  // Получить количество разблокированных достижений
  Future<int> getUnlockedAchievementsCount() async {
    final achievements = await getAchievements();
    return achievements.where((a) => a.isUnlocked).length;
  }

  // Получить общее количество достижений
  Future<int> getTotalAchievementsCount() async {
    final achievements = await getAchievements();
    return achievements.length;
  }

  // Получить прогресс достижений в процентах
  Future<double> getAchievementsProgress() async {
    final unlocked = await getUnlockedAchievementsCount();
    final total = await getTotalAchievementsCount();
    if (total == 0) return 0.0;
    return unlocked / total;
  }
}

