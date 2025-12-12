import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'boxes_items_screen.dart';
import 'move_planner_screen.dart';
import 'checklists_screen.dart';
import 'new_home_tasks_screen.dart';
import 'moving_tips_screen.dart';
import 'move_statistics_screen.dart';
import 'about_screen.dart';
import 'voice_notes_screen.dart';
import 'budget_tracker_screen.dart';
import 'achievements_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
            children: [
              _buildDashboardCard(
                context,
                '📦',
                'Boxes & Items',
                AppColors.primary,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BoxesItemsScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '🗓️',
                'Move Planner',
                AppColors.accent,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MovePlannerScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '📋',
                'Checklists',
                AppColors.success,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChecklistsScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '🏠',
                'New Home Tasks',
                AppColors.warning,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewHomeTasksScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '🧠',
                'Moving Tips',
                AppColors.primaryDark,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MovingTipsScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '📊',
                'Move Statistics',
                AppColors.success,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MoveStatisticsScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                'ℹ️',
                'About',
                AppColors.textSecondary,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AboutScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '🎤',
                'Voice Notes',
                AppColors.accent,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VoiceNotesScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '💰',
                'Budget Tracker',
                AppColors.success,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BudgetTrackerScreen(),
                  ),
                ),
              ),
              _buildDashboardCard(
                context,
                '🏆',
                'Achievements',
                AppColors.warning,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AchievementsScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context,
    String emoji,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
