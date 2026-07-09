import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/constants/reward_tiers.dart';
import 'package:get_slip_mobile_application/core/theme/app_theme.dart';
import 'package:get_slip_mobile_application/core/utils/date_formatters.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/widgets/primary_button.dart';
import 'package:get_slip_mobile_application/widgets/reward_progress_bar.dart';

class ReceiptAcceptedScreen extends StatelessWidget {
  const ReceiptAcceptedScreen({super.key, required this.receipt});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: AppColors.successLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: AppColors.successGreen,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    AppStrings.receiptAccepted,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You earned ${DateFormatters.points(receipt.pointsEarned)} pts',
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: AppTheme.cardDecoration,
                    child: Column(
                      children: [
                        Text(
                          DateFormatters.points(app.totalPoints),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${DateFormatters.cashValue(app.totalPoints)} cash value',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        RewardProgressBar(currentPoints: app.totalPoints),
                        const SizedBox(height: 8),
                        Text(
                          '${DateFormatters.points(RewardTiers.rewardMilestonePoints - app.totalPoints)} pts to \$${RewardTiers.rewardMilestoneCash.toInt()} reward',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    label: AppStrings.viewMyPoints,
                    onPressed: () => context.go('/home'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.go('/scan'),
                    child: const Text(AppStrings.scanAnother),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
