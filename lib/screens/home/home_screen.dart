import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/utils/date_formatters.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/screens/shell/main_shell.dart';
import 'package:get_slip_mobile_application/widgets/points_card.dart';
import 'package:get_slip_mobile_application/widgets/receipt_list_tile.dart';
import 'package:get_slip_mobile_application/widgets/reward_progress_bar.dart';
import 'package:get_slip_mobile_application/widgets/scan_cta_card.dart';
import 'package:get_slip_mobile_application/widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        if (!app.initialized) {
          return const ShellScaffold(
            title: AppStrings.home,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return ShellScaffold(
          title: AppStrings.home,
          showNotification: true,
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PointsCard(points: app.totalPoints),
                const SizedBox(height: 16),
                RewardProgressBar(currentPoints: app.totalPoints),
                const SizedBox(height: 20),
                ScanCtaCard(onTap: () => context.push('/scan')),
                const SizedBox(height: 24),
                SectionHeader(
                  title: AppStrings.recentActivity,
                  actionLabel: AppStrings.viewAll,
                  onAction: () => context.push('/activity'),
                ),
                const SizedBox(height: 8),
                _RecentActivityList(receipts: app.recentReceipts),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RecentActivityList extends StatelessWidget {
  const _RecentActivityList({required this.receipts});

  final List<Receipt> receipts;

  @override
  Widget build(BuildContext context) {
    if (receipts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'No receipts yet. Scan your first receipt to earn points!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: receipts
            .map(
              (receipt) => ReceiptListTile(
                storeName: receipt.storeName,
                dateLabel: DateFormatters.shortDate(receipt.date),
                pointsLabel: '+ ${DateFormatters.points(receipt.pointsEarned)} pts',
                amountLabel: '\$${receipt.total.toStringAsFixed(2)}',
                showPoints: receipt.status == ReceiptStatus.processed,
              ),
            )
            .toList(),
      ),
    );
  }
}
