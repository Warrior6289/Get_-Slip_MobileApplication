import 'package:get_slip_mobile_application/models/models.dart';

class RewardTiers {
  RewardTiers._();

  static const int rewardMilestonePoints = 25000;
  static const double rewardMilestoneCash = 25;
  static const int minPointsPerReceipt = 500;

  static const List<RewardTier> tiers = [
    RewardTier(
      label: '\$5 PayPal Cash',
      pointsRequired: 5000,
      cashAmount: 5,
    ),
    RewardTier(
      label: '\$10 PayPal Cash',
      pointsRequired: 10000,
      cashAmount: 10,
    ),
    RewardTier(
      label: '\$25 PayPal Cash',
      pointsRequired: 25000,
      cashAmount: 25,
    ),
  ];

  static int calculatePointsForTotal(double total) {
    final calculated = (total * 100).round();
    return calculated < minPointsPerReceipt ? minPointsPerReceipt : calculated;
  }
}
