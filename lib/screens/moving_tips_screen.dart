import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class MovingTipsScreen extends StatelessWidget {
  const MovingTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Moving Tips'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTipCard(
            '📦 Efficient Packing',
            'Use clearly labeled boxes and pack room by room to simplify unpacking.',
            AppColors.primary,
          ),
          _buildTipCard(
            '🔑 Essentials Box',
            'Pack a box with essential items you\'ll need on your first night (medications, toiletries, chargers).',
            AppColors.accent,
          ),
          _buildTipCard(
            '📅 Plan Ahead',
            'Create a detailed moving schedule with specific tasks and deadlines.',
            AppColors.success,
          ),
          _buildTipCard(
            '🛋 Furniture Prep',
            'Disassemble large furniture and keep screws and bolts in labeled bags.',
            AppColors.warning,
          ),
          _buildTipCard(
            '🗂 Document Organization',
            'Keep important documents (passports, leases, contracts) separate and easily accessible.',
            AppColors.primaryDark,
          ),
          _buildTipCard(
            '🧸 Moving with Kids',
            'Prepare special bags with toys and activities to keep children comfortable and occupied.',
            AppColors.accent,
          ),
          _buildTipCard(
            '🐾 Pet Moving Tips',
            'Ensure pets have ID tags, and maintain familiar routines during the move.',
            AppColors.success,
          ),
          _buildTipCard(
            '🚚 Choosing Movers',
            'If hiring movers, confirm quotes, insurance coverage, and clearly communicate expectations.',
            AppColors.warning,
          ),
          _buildTipCard(
            '🧹 Cleaning Strategy',
            'Perform thorough cleaning after packing each room to ease final cleaning efforts.',
            AppColors.primary,
          ),
          _buildTipCard(
            '📌 Address Change',
            'Notify relevant parties about your new address early to avoid missing important mail.',
            AppColors.success,
          ),
          _buildTipCard(
            '💡 Packing Supplies',
            'Stock up on quality boxes, packing tape, bubble wrap, and markers before starting.',
            AppColors.accent,
          ),
          _buildTipCard(
            '📱 Digital Organization',
            'Take photos of valuable items and keep digital copies of important documents.',
            AppColors.primaryDark,
          ),
          _buildTipCard(
            '🌡️ Climate Control',
            'Consider temperature-sensitive items and pack accordingly for long-distance moves.',
            AppColors.warning,
          ),
          _buildTipCard(
            '🔋 Power Planning',
            'Ensure all devices are fully charged and have portable chargers available.',
            AppColors.success,
          ),
          _buildTipCard(
            '🏥 Medical Preparation',
            'Refill prescriptions and pack a first-aid kit for the moving journey.',
            AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(String title, String description, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      title.split(' ').first,
                      style: TextStyle(
                        fontSize: 20,
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title.split(' ').skip(1).join(' '),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

