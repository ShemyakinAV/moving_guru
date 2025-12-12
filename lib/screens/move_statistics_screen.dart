import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/box_service.dart';
import '../services/move_task_service.dart';
import '../services/checklist_service.dart';
import '../services/new_home_task_service.dart';
import '../services/achievement_service.dart';
import '../services/voice_note_service.dart';
import '../services/budget_service.dart';

class MoveStatisticsScreen extends StatefulWidget {
  const MoveStatisticsScreen({super.key});

  @override
  State<MoveStatisticsScreen> createState() => _MoveStatisticsScreenState();
}

class _MoveStatisticsScreenState extends State<MoveStatisticsScreen> {
  final BoxService _boxService = BoxService();
  final MoveTaskService _moveTaskService = MoveTaskService();
  final ChecklistService _checklistService = ChecklistService();
  final NewHomeTaskService _newHomeTaskService = NewHomeTaskService();
  final AchievementService _achievementService = AchievementService();
  final VoiceNoteService _voiceNoteService = VoiceNoteService();
  final BudgetService _budgetService = BudgetService();

  int _totalBoxes = 0;
  int _packedBoxes = 0;
  int _totalMoveTasks = 0;
  int _completedMoveTasks = 0;
  int _totalChecklists = 0;
  int _completedChecklists = 0;
  int _totalNewHomeTasks = 0;
  int _completedNewHomeTasks = 0;
  int _totalVoiceNotes = 0;
  int _totalBudgetItems = 0;
  int _unlockedAchievements = 0;
  int _totalAchievements = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final boxes = await _boxService.getBoxes();
    final moveTasks = await _moveTaskService.getTasks();
    final checklists = await _checklistService.getChecklists();
    final newHomeTasks = await _newHomeTaskService.getTasks();
    final voiceNotes = await _voiceNoteService.getVoiceNotes();
    final budgetItems = await _budgetService.getBudgetItems();
    final achievements = await _achievementService.getAchievements();

    setState(() {
      _totalBoxes = boxes.length;
      _packedBoxes = boxes.where((box) => box.status == 'Ready').length;
      
      _totalMoveTasks = moveTasks.length;
      _completedMoveTasks = moveTasks.where((task) => task.status == 'Completed').length;
      
      _totalChecklists = checklists.length;
      _completedChecklists = checklists.where((checklist) {
        return checklist.tasks.every((task) => task.isCompleted);
      }).length;
      
      _totalNewHomeTasks = newHomeTasks.length;
      _completedNewHomeTasks = newHomeTasks.where((task) => task.isCompleted).length;
      
      _totalVoiceNotes = voiceNotes.length;
      _totalBudgetItems = budgetItems.length;
      _unlockedAchievements = achievements.where((a) => a.isUnlocked).length;
      _totalAchievements = achievements.length;
    });
    
    // Проверяем и обновляем достижения
    await _achievementService.checkAndUpdateAchievements(
      boxesPacked: _packedBoxes,
      tasksCompleted: _completedMoveTasks + _completedNewHomeTasks,
      checklistsFinished: _completedChecklists,
      voiceNotesCreated: _totalVoiceNotes,
      budgetItemsTracked: _totalBudgetItems,
    );
  }

  double get _overallProgress {
    final totalItems = _totalBoxes + _totalMoveTasks + _totalChecklists + _totalNewHomeTasks + _totalVoiceNotes + _totalBudgetItems + _totalAchievements;
    if (totalItems == 0) return 0.0;
    
    final completedItems = _packedBoxes + _completedMoveTasks + _completedChecklists + _completedNewHomeTasks + _totalVoiceNotes + _totalBudgetItems + _unlockedAchievements;
    return completedItems / totalItems;
  }

  String get _motivationalMessage {
    final progress = _overallProgress;
    if (progress == 0.0) {
      return 'Let\'s get started with your move!';
    } else if (progress < 0.25) {
      return 'Great start! Every step counts towards your goal.';
    } else if (progress < 0.5) {
      return 'You\'re making excellent progress! Keep going!';
    } else if (progress < 0.75) {
      return 'You\'re more than halfway there! Amazing work!';
    } else if (progress < 1.0) {
      return 'Almost there! You\'re doing fantastic!';
    } else {
      return 'Congratulations! You\'re all set for your move! 🎉';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Move Statistics'),
        backgroundColor: AppColors.primary,
      ),
      body: RefreshIndicator(
        onRefresh: _loadStatistics,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'Overall Progress',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: _overallProgress,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _overallProgress == 1.0 ? AppColors.success : AppColors.primary,
                        ),
                        minHeight: 12,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${(_overallProgress * 100).round()}%',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _motivationalMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildStatCard(
                '📦 Boxes Packed',
                '$_packedBoxes of $_totalBoxes boxes',
                _totalBoxes > 0 ? _packedBoxes / _totalBoxes : 0.0,
                AppColors.primary,
                Icons.inbox,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                '✅ Move Tasks Completed',
                '$_completedMoveTasks of $_totalMoveTasks tasks',
                _totalMoveTasks > 0 ? _completedMoveTasks / _totalMoveTasks : 0.0,
                AppColors.accent,
                Icons.task_alt,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                '📋 Checklists Completed',
                '$_completedChecklists of $_totalChecklists checklists',
                _totalChecklists > 0 ? _completedChecklists / _totalChecklists : 0.0,
                AppColors.success,
                Icons.checklist,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                '🏠 New Home Tasks',
                '$_completedNewHomeTasks of $_totalNewHomeTasks tasks',
                _totalNewHomeTasks > 0 ? _completedNewHomeTasks / _totalNewHomeTasks : 0.0,
                AppColors.warning,
                Icons.home,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                '🎤 Voice Notes',
                '$_totalVoiceNotes created',
                1.0, // Всегда 100% для созданных заметок
                AppColors.accent,
                Icons.mic,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                '💰 Budget Items',
                '$_totalBudgetItems tracked',
                1.0, // Всегда 100% для отслеживаемых статей
                AppColors.success,
                Icons.account_balance_wallet,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                '🏆 Achievements',
                '$_unlockedAchievements of $_totalAchievements unlocked',
                _totalAchievements > 0 ? _unlockedAchievements / _totalAchievements : 0.0,
                AppColors.warning,
                Icons.emoji_events,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '💡 Tips for Better Progress',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTipItem(
                        'Start with one room at a time',
                        'Focus on completing one area before moving to the next.',
                      ),
                      _buildTipItem(
                        'Use the checklists',
                        'Follow the built-in checklists to ensure nothing is missed.',
                      ),
                      _buildTipItem(
                        'Set realistic deadlines',
                        'Break down large tasks into smaller, manageable ones.',
                      ),
                      _buildTipItem(
                        'Track your progress',
                        'Regularly check this screen to stay motivated.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String subtitle, double progress, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).round()}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
