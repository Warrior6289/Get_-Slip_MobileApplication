import 'package:get_slip_mobile_application/core/constants/reward_tiers.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:uuid/uuid.dart';

class PointsService {
  PointsService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  int calculatePoints(double total) => RewardTiers.calculatePointsForTotal(total);

  PointsTransaction createEarnedTransaction({
    required Receipt receipt,
  }) {
    return PointsTransaction(
      id: _uuid.v4(),
      type: PointsTransactionType.earned,
      amount: receipt.pointsEarned,
      receiptId: receipt.id,
      description: '${receipt.storeName} receipt',
      timestamp: DateTime.now(),
    );
  }

  PointsTransaction createRedemptionTransaction({
    required RewardTier tier,
  }) {
    return PointsTransaction(
      id: _uuid.v4(),
      type: PointsTransactionType.redeemed,
      amount: -tier.pointsRequired,
      description: 'Redeemed ${tier.label}',
      timestamp: DateTime.now(),
    );
  }
}
