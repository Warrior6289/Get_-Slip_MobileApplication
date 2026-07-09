import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:get_slip_mobile_application/core/constants/reward_tiers.dart';
import 'package:get_slip_mobile_application/models/models.dart';

class LocalStorageService {
  static const _userBoxName = 'user_box';
  static const _receiptsBoxName = 'receipts_box';
  static const _transactionsBoxName = 'transactions_box';
  static const _onboardingKey = 'onboarding_complete';
  static const _seededKey = 'data_seeded';

  final Uuid _uuid = const Uuid();

  late Box<String> _userBox;
  late Box<String> _receiptsBox;
  late Box<String> _transactionsBox;
  late SharedPreferences _prefs;

  Future<void> init() async {
    await Hive.initFlutter();
    _userBox = await Hive.openBox<String>(_userBoxName);
    _receiptsBox = await Hive.openBox<String>(_receiptsBoxName);
    _transactionsBox = await Hive.openBox<String>(_transactionsBoxName);
    _prefs = await SharedPreferences.getInstance();

    if (!(_prefs.getBool(_seededKey) ?? false)) {
      await _seedDemoData();
      await _prefs.setBool(_seededKey, true);
    }
  }

  bool get isOnboardingComplete => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingComplete() async {
    await _prefs.setBool(_onboardingKey, true);
  }

  UserProfile getUserProfile() {
    final json = _userBox.get('profile');
    if (json == null) {
      return UserProfile(
        name: 'Sarah Johnson',
        email: 'sarah.j@email.com',
        referralCode: 'SARAHJ',
        paypalEmail: 'sarah.j@paypal.com',
        joinDate: DateTime(2025, 3, 15),
        totalPoints: 12540,
      );
    }
    return UserProfile.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _userBox.put('profile', jsonEncode(profile.toJson()));
  }

  List<Receipt> getReceipts() {
    return _receiptsBox.values
        .map((e) => Receipt.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> saveReceipt(Receipt receipt) async {
    await _receiptsBox.put(receipt.id, jsonEncode(receipt.toJson()));
  }

  Receipt? getReceiptById(String id) {
    final json = _receiptsBox.get(id);
    if (json == null) return null;
    return Receipt.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  List<PointsTransaction> getTransactions() {
    return _transactionsBox.values
        .map((e) =>
            PointsTransaction.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> saveTransaction(PointsTransaction transaction) async {
    await _transactionsBox.put(
      transaction.id,
      jsonEncode(transaction.toJson()),
    );
  }

  Future<String> persistReceiptImage(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(dir.path, 'receipts'));
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }

    final extension = p.extension(sourcePath);
    final fileName = '${_uuid.v4()}$extension';
    final destination = File(p.join(receiptsDir.path, fileName));
    await File(sourcePath).copy(destination.path);
    return destination.path;
  }

  Future<void> resetAllData() async {
    await _userBox.clear();
    await _receiptsBox.clear();
    await _transactionsBox.clear();
    await _prefs.remove(_seededKey);
    await _prefs.remove(_onboardingKey);
    await init();
  }

  Future<void> _seedDemoData() async {
    final user = UserProfile(
      name: 'Sarah Johnson',
      email: 'sarah.j@email.com',
      referralCode: 'SARAHJ',
      paypalEmail: 'sarah.j@paypal.com',
      joinDate: DateTime(2025, 3, 15),
      totalPoints: 12540,
    );
    await saveUserProfile(user);

    final receipts = [
      Receipt(
        id: _uuid.v4(),
        storeName: 'Walmart',
        date: DateTime(2026, 7, 8),
        subtotal: 45.67,
        tax: 3.21,
        total: 48.88,
        status: ReceiptStatus.processed,
        pointsEarned: 500,
        items: [
          ReceiptItem(name: 'Organic Milk', quantity: 1, price: 3.49),
          ReceiptItem(name: 'Bread', quantity: 1, price: 2.99),
        ],
      ),
      Receipt(
        id: _uuid.v4(),
        storeName: 'Target',
        date: DateTime(2026, 7, 5),
        subtotal: 32.10,
        tax: 2.40,
        total: 34.50,
        status: ReceiptStatus.processed,
        pointsEarned: 500,
        items: [
          ReceiptItem(name: 'Paper Towels', quantity: 1, price: 12.99),
        ],
      ),
      Receipt(
        id: _uuid.v4(),
        storeName: 'Safeway',
        date: DateTime(2026, 7, 2),
        subtotal: 28.00,
        tax: 2.10,
        total: 30.10,
        status: ReceiptStatus.processed,
        pointsEarned: 500,
        items: [
          ReceiptItem(name: 'Fresh Produce', quantity: 1, price: 15.00),
        ],
      ),
      Receipt(
        id: _uuid.v4(),
        storeName: 'Costco',
        date: DateTime(2026, 7, 9),
        subtotal: 89.99,
        tax: 6.50,
        total: 96.49,
        status: ReceiptStatus.pending,
        pointsEarned: 0,
        items: [
          ReceiptItem(name: 'Bulk Items', quantity: 1, price: 89.99),
        ],
      ),
    ];

    for (final receipt in receipts) {
      await saveReceipt(receipt);
    }

    final transactions = [
      PointsTransaction(
        id: _uuid.v4(),
        type: PointsTransactionType.earned,
        amount: 500,
        description: 'Walmart receipt',
        timestamp: DateTime(2026, 7, 8, 14, 30),
      ),
      PointsTransaction(
        id: _uuid.v4(),
        type: PointsTransactionType.earned,
        amount: 500,
        description: 'Target receipt',
        timestamp: DateTime(2026, 7, 5, 11, 15),
      ),
      PointsTransaction(
        id: _uuid.v4(),
        type: PointsTransactionType.earned,
        amount: 500,
        description: 'Safeway receipt',
        timestamp: DateTime(2026, 7, 2, 18, 45),
      ),
      PointsTransaction(
        id: _uuid.v4(),
        type: PointsTransactionType.referral,
        amount: 2000,
        description: 'Friend referral bonus',
        timestamp: DateTime(2026, 6, 20, 10, 0),
      ),
    ];

    for (final transaction in transactions) {
      await saveTransaction(transaction);
    }
  }
}
