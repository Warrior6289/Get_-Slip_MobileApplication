import 'package:flutter/material.dart';
import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/widgets/store_logo_avatar.dart';

class ReceiptListTile extends StatelessWidget {
  const ReceiptListTile({
    super.key,
    required this.storeName,
    required this.dateLabel,
    required this.pointsLabel,
    required this.amountLabel,
    this.showPoints = true,
    this.onTap,
  });

  final String storeName;
  final String dateLabel;
  final String pointsLabel;
  final String amountLabel;
  final bool showPoints;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            StoreLogoAvatar(storeName: storeName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    storeName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateLabel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (showPoints)
                  Text(
                    pointsLabel,
                    style: const TextStyle(
                      color: AppColors.successGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                Text(
                  amountLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
