import 'package:flutter/material.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../widgets/custom_card.dart';

class WellbeingCard extends StatelessWidget {
  final String emoji;
  final String category;
  final String title;

  const WellbeingCard({
    super.key,
    required this.emoji,
    required this.category,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getBackgroundColor(),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category, style: AppTextStyles.cardSubtitle),
                const SizedBox(height: 4),
                Text(title, style: AppTextStyles.cardTitle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (category.toLowerCase()) {
      case 'nutrition':
        return Colors.green[50] ?? Colors.green.withValues(alpha: 0.1);
      case 'activity':
        return Colors.orange[50] ?? Colors.orange.withValues(alpha: 0.1);
      default:
        return Colors.blue[50] ?? Colors.blue.withValues(alpha: 0.1);
    }
  }
}