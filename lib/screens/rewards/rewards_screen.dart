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
import 'package:get_slip_mobile_application/screens/shell/main_shell.dart';
import 'package:get_slip_mobile_application/widgets/points_card.dart';
import 'package:get_slip_mobile_application/widgets/primary_button.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return ShellScaffold(
          title: AppStrings.rewards,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryPurple,
                        AppColors.primaryPurple.withValues(alpha: 0.85),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.card_giftcard, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          AppStrings.redeemTitle,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PointsCard(points: app.totalPoints),
                const SizedBox(height: 20),
                const Text(
                  'Redeem Options',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...RewardTiers.tiers.map(
                  (tier) => _RewardTierTile(
                    tier: tier,
                    canRedeem: app.totalPoints >= tier.pointsRequired,
                    onRedeem: () => _redeem(context, app, tier),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  AppStrings.howItWorks,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.push('/how-it-works'),
                  child: const Text('Learn how Get Slip works'),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.cardDecoration,
                  child: const Row(
                    children: [
                      _HowItWorksStep(
                        icon: Icons.document_scanner_outlined,
                        label: 'Scan\nReceipts',
                      ),
                      Icon(Icons.arrow_forward, color: AppColors.textMuted),
                      _HowItWorksStep(
                        icon: Icons.monetization_on_outlined,
                        label: 'Earn\nPoints',
                      ),
                      Icon(Icons.arrow_forward, color: AppColors.textMuted),
                      _HowItWorksStep(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Get\nRewarded',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _redeem(
    BuildContext context,
    AppProvider app,
    RewardTier tier,
  ) async {
    if (app.totalPoints < tier.pointsRequired) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You need ${DateFormatters.points(tier.pointsRequired - app.totalPoints)} more points',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Redemption'),
        content: Text(
          'Redeem ${DateFormatters.points(tier.pointsRequired)} points for ${tier.label}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await app.redeemReward(tier);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Successfully redeemed ${tier.label}! (Simulated payout)'
              : 'Redemption failed',
        ),
      ),
    );
  }
}

class _RewardTierTile extends StatelessWidget {
  const _RewardTierTile({
    required this.tier,
    required this.canRedeem,
    required this.onRedeem,
  });

  final RewardTier tier;
  final bool canRedeem;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF003087).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'PayPal',
              style: TextStyle(
                color: Color(0xFF003087),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tier.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${DateFormatters.points(tier.pointsRequired)} pts',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          PrimaryButton(
            label: 'Redeem',
            onPressed: canRedeem ? onRedeem : null,
            enabled: canRedeem,
          ).copyWithSized(width: 100, height: 40),
        ],
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  const _HowItWorksStep({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryPurple, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

extension on PrimaryButton {
  Widget copyWithSized({required double width, required double height}) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              AppColors.primaryPurple.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
