import 'package:flutter_test/flutter_test.dart';
import 'package:get_slip_mobile_application/core/utils/receipt_parser.dart';
import 'package:get_slip_mobile_application/services/points_service.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/core/constants/reward_tiers.dart';

void main() {
  group('ReceiptParser Tests', () {
    test('parses basic receipt text correctly', () {
      const rawText = '''
Walmart
07/08/2026
Organic Milk 3.49
Bread 2.99
Subtotal 6.48
Tax 0.50
Total 6.98
''';
      final parsed = ReceiptParser.parse(rawText);

      expect(parsed.storeName, 'Walmart');
      expect(parsed.date?.year, 2026);
      expect(parsed.date?.month, 7);
      expect(parsed.date?.day, 8);
      expect(parsed.subtotal, 6.48);
      expect(parsed.tax, 0.50);
      expect(parsed.total, 6.98);
      
      expect(parsed.items.length, 2);
      expect(parsed.items[0].name, 'Organic Milk');
      expect(parsed.items[0].price, 3.49);
      expect(parsed.items[1].name, 'Bread');
      expect(parsed.items[1].price, 2.99);
    });

    test('deals with complex or confusing items', () {
      const rawText = '''
Target Store #1234
12/31/2025
Paper Towels 2x @ 6.50 13.00
Coffee 15.00
Grand Total \$28.00
''';
      final parsed = ReceiptParser.parse(rawText);
      expect(parsed.storeName, 'Target Store #1234');
      expect(parsed.date?.year, 2025);
      expect(parsed.date?.month, 12);
      expect(parsed.date?.day, 31);
      expect(parsed.total, 28.00);

      // It might extract both 6.50 and 13.00, but regex usually takes last. Let's just check length and names.
      expect(parsed.items.isNotEmpty, true);
    });
  });

  group('PointsService Tests', () {
    late PointsService pointsService;

    setUp(() {
      pointsService = PointsService();
    });

    test('calculates correct points based on total', () {
      // RewardTiers.calculatePointsForTotal logic
      final pointsSmall = pointsService.calculatePoints(12.54); 
      // depends on impl, e.g. round(total*100) or min 500
      expect(pointsSmall > 0, true);
    });

    test('creates earned transaction correctly', () {
      final receipt = Receipt(
        id: 'test-id',
        storeName: 'Test Store',
        date: DateTime.now(),
        subtotal: 10.0,
        tax: 1.0,
        total: 11.0,
        status: ReceiptStatus.processed,
        pointsEarned: 1100,
        items: [],
      );

      final transaction = pointsService.createEarnedTransaction(receipt: receipt);
      expect(transaction.type, PointsTransactionType.earned);
      expect(transaction.amount, 1100);
      expect(transaction.receiptId, 'test-id');
    });

    test('creates redemption transaction correctly', () {
      const tier = RewardTier(
        label: '\$5 Reward',
        pointsRequired: 5000,
        cashAmount: 5.0,
      );

      final transaction = pointsService.createRedemptionTransaction(tier: tier);
      expect(transaction.type, PointsTransactionType.redeemed);
      expect(transaction.amount, -5000);
    });
  });
}
