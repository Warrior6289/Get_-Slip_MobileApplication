import 'package:flutter/material.dart';
import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/reward_tiers.dart';
import 'package:get_slip_mobile_application/core/theme/app_theme.dart';
import 'package:get_slip_mobile_application/core/utils/date_formatters.dart';

class RewardProgressBar extends StatelessWidget {
  const RewardProgressBar({
    super.key,
    required this.currentPoints,
  });

  final int currentPoints;

  @override
  Widget build(BuildContext context) {
    final progress = (currentPoints / RewardTiers.rewardMilestonePoints)
        .clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${RewardTiers.rewardMilestoneCash.toInt()} Reward',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Text(
                '${DateFormatters.points(currentPoints)} / ${DateFormatters.points(RewardTiers.rewardMilestonePoints)} pts',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.borderLight,
              color: AppColors.primaryPurple,
            ),
          ),
        ],
      ),
    );
  }
}
