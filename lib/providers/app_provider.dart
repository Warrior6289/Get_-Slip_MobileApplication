import 'package:flutter/foundation.dart';

import 'package:get_slip_mobile_application/core/constants/reward_tiers.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/services/local_storage_service.dart';
import 'package:get_slip_mobile_application/services/points_service.dart';
import 'package:uuid/uuid.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({
    required LocalStorageService storage,
    PointsService? pointsService,
    Uuid? uuid,
  })  : _storage = storage,
        _pointsService = pointsService ?? PointsService(),
        _uuid = uuid ?? const Uuid();

  final LocalStorageService _storage;
  final PointsService _pointsService;
  final Uuid _uuid;

  bool _initialized = false;
  bool _loading = false;
  UserProfile? _user;
  List<Receipt> _receipts = [];
  List<PointsTransaction> _transactions = [];

  bool get initialized => _initialized;
  bool get loading => _loading;
  UserProfile get user => _user!;
  List<Receipt> get receipts => List.unmodifiable(_receipts);
  List<PointsTransaction> get transactions => List.unmodifiable(_transactions);
  bool get isOnboardingComplete => _storage.isOnboardingComplete;

  int get totalPoints => _user?.totalPoints ?? 0;

  double get rewardProgress =>
      (totalPoints / RewardTiers.rewardMilestonePoints).clamp(0.0, 1.0);

  List<Receipt> get recentReceipts => _receipts.take(5).toList();

  Future<void> initialize() async {
    if (_initialized) return;
    _loading = true;
    notifyListeners();

    await _storage.init();
    _reloadFromStorage();

    _initialized = true;
    _loading = false;
    notifyListeners();
  }

  void _reloadFromStorage() {
    _user = _storage.getUserProfile();
    _receipts = _storage.getReceipts();
    _transactions = _storage.getTransactions();
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingComplete();
    notifyListeners();
  }

  List<Receipt> receiptsByStatus(ReceiptStatus? status) {
    if (status == null) return _receipts;
    return _receipts.where((r) => r.status == status).toList();
  }

  Future<Receipt> submitReceipt({
    required String storeName,
    required DateTime date,
    required double subtotal,
    required double tax,
    required double total,
    required List<ReceiptItem> items,
    String? imagePath,
  }) async {
    final points = _pointsService.calculatePoints(total);
    final receipt = Receipt(
      id: _uuid.v4(),
      imagePath: imagePath,
      storeName: storeName,
      date: date,
      subtotal: subtotal,
      tax: tax,
      total: total,
      status: ReceiptStatus.processed,
      pointsEarned: points,
      items: items,
    );

    await _storage.saveReceipt(receipt);

    final transaction = _pointsService.createEarnedTransaction(receipt: receipt);
    await _storage.saveTransaction(transaction);

    final updatedUser = _user!.copyWith(totalPoints: _user!.totalPoints + points);
    await _storage.saveUserProfile(updatedUser);

    _reloadFromStorage();
    notifyListeners();
    return receipt;
  }

  Future<bool> redeemReward(RewardTier tier) async {
    if (totalPoints < tier.pointsRequired) return false;

    final transaction =
        _pointsService.createRedemptionTransaction(tier: tier);
    await _storage.saveTransaction(transaction);

    final updatedUser = _user!.copyWith(
      totalPoints: _user!.totalPoints - tier.pointsRequired,
    );
    await _storage.saveUserProfile(updatedUser);

    _reloadFromStorage();
    notifyListeners();
    return true;
  }

  Future<String> persistReceiptImage(String sourcePath) {
    return _storage.persistReceiptImage(sourcePath);
  }

  Future<void> logout() async {
    await _storage.resetAllData();
    _reloadFromStorage();
    notifyListeners();
  }
}
