import 'package:flutter/material.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../widgets/custom_card.dart';

class RecentRecordCard extends StatelessWidget {
  const RecentRecordCard({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.medication,
              color: Colors.red[400],
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New Medication - 1 Aug 2025',
                     style: AppTextStyles.cardSubtitle),
                SizedBox(height: 4),
                Text('Atorvastatin 20mg', style: AppTextStyles.cardTitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}