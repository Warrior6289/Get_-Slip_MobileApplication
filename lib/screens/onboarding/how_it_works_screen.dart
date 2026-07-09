import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/theme/app_theme.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/widgets/primary_button.dart';

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key, this.fromOnboarding = false});

  final bool fromOnboarding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: fromOnboarding
          ? null
          : AppBar(title: const Text(AppStrings.howItWorks)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (fromOnboarding) ...[
                const SizedBox(height: 24),
                const Text(
                  'Welcome to Get Slip',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Earn rewards from everyday receipts',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
              const Spacer(),
              _StepCard(
                step: 1,
                icon: Icons.document_scanner_outlined,
                title: 'Scan Receipts',
                description: 'Snap a photo of any receipt from your favorite stores.',
              ),
              const SizedBox(height: 16),
              _StepCard(
                step: 2,
                icon: Icons.monetization_on_outlined,
                title: 'Earn Points',
                description: 'Get points for every valid receipt you submit.',
              ),
              const SizedBox(height: 16),
              _StepCard(
                step: 3,
                icon: Icons.account_balance_wallet_outlined,
                title: 'Get Rewarded',
                description: 'Redeem your points for cash via PayPal.',
              ),
              const Spacer(),
              PrimaryButton(
                label: fromOnboarding ? 'Get Started' : 'Start Scanning',
                onPressed: () async {
                  if (fromOnboarding) {
                    await context.read<AppProvider>().completeOnboarding();
                    if (context.mounted) context.go('/home');
                  } else {
                    context.pop();
                  }
                },
              ),
              if (!fromOnboarding) const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.icon,
    required this.title,
    required this.description,
  });

  final int step;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryPurple),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$step. $title',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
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
