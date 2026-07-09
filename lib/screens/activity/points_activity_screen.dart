import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/utils/date_formatters.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/widgets/store_logo_avatar.dart';

class PointsActivityScreen extends StatelessWidget {
  const PointsActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.pointsActivity),
      ),
      body: Consumer<AppProvider>(
        builder: (context, app, _) {
          final transactions = app.transactions;

          if (transactions.isEmpty) {
            return const Center(
              child: Text(
                'No points activity yet',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final tx = transactions[index];
              final isPositive = tx.amount > 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    StoreLogoAvatar(
                      storeName: _storeFromDescription(tx.description),
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.description,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            DateFormatters.shortDate(tx.timestamp),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${isPositive ? '+' : ''}${DateFormatters.points(tx.amount.abs())} pts',
                      style: TextStyle(
                        color: isPositive
                            ? AppColors.successGreen
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _storeFromDescription(String description) {
    if (description.toLowerCase().contains('walmart')) return 'Walmart';
    if (description.toLowerCase().contains('target')) return 'Target';
    if (description.toLowerCase().contains('safeway')) return 'Safeway';
    if (description.toLowerCase().contains('referral')) return 'Referral';
    if (description.toLowerCase().contains('redeemed')) return 'PayPal';
    return description.split(' ').first;
  }
}
