enum ReceiptStatus { pending, processed }

enum PointsTransactionType { earned, redeemed, referral }

class ReceiptItem {
  ReceiptItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  final String name;
  final int quantity;
  final double price;

  double get lineTotal => quantity * price;

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'price': price,
      };

  factory ReceiptItem.fromJson(Map<String, dynamic> json) => ReceiptItem(
        name: json['name'] as String? ?? '',
        quantity: json['quantity'] as int? ?? 1,
        price: (json['price'] as num?)?.toDouble() ?? 0,
      );

  ReceiptItem copyWith({String? name, int? quantity, double? price}) =>
      ReceiptItem(
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        price: price ?? this.price,
      );
}

class Receipt {
  Receipt({
    required this.id,
    required this.storeName,
    required this.date,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.status,
    required this.pointsEarned,
    required this.items,
    this.imagePath,
  });

  final String id;
  final String? imagePath;
  final String storeName;
  final DateTime date;
  final double subtotal;
  final double tax;
  final double total;
  final ReceiptStatus status;
  final int pointsEarned;
  final List<ReceiptItem> items;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'storeName': storeName,
        'date': date.toIso8601String(),
        'subtotal': subtotal,
        'tax': tax,
        'total': total,
        'status': status.name,
        'pointsEarned': pointsEarned,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory Receipt.fromJson(Map<String, dynamic> json) => Receipt(
        id: json['id'] as String,
        imagePath: json['imagePath'] as String?,
        storeName: json['storeName'] as String? ?? 'Unknown Store',
        date: DateTime.parse(json['date'] as String),
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        tax: (json['tax'] as num?)?.toDouble() ?? 0,
        total: (json['total'] as num?)?.toDouble() ?? 0,
        status: ReceiptStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ReceiptStatus.pending,
        ),
        pointsEarned: json['pointsEarned'] as int? ?? 0,
        items: (json['items'] as List<dynamic>?)
                ?.map((e) => ReceiptItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  Receipt copyWith({
    String? id,
    String? imagePath,
    String? storeName,
    DateTime? date,
    double? subtotal,
    double? tax,
    double? total,
    ReceiptStatus? status,
    int? pointsEarned,
    List<ReceiptItem>? items,
  }) =>
      Receipt(
        id: id ?? this.id,
        imagePath: imagePath ?? this.imagePath,
        storeName: storeName ?? this.storeName,
        date: date ?? this.date,
        subtotal: subtotal ?? this.subtotal,
        tax: tax ?? this.tax,
        total: total ?? this.total,
        status: status ?? this.status,
        pointsEarned: pointsEarned ?? this.pointsEarned,
        items: items ?? this.items,
      );
}

class PointsTransaction {
  PointsTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.timestamp,
    this.receiptId,
  });

  final String id;
  final PointsTransactionType type;
  final int amount;
  final String? receiptId;
  final String description;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'receiptId': receiptId,
        'description': description,
        'timestamp': timestamp.toIso8601String(),
      };

  factory PointsTransaction.fromJson(Map<String, dynamic> json) =>
      PointsTransaction(
        id: json['id'] as String,
        type: PointsTransactionType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => PointsTransactionType.earned,
        ),
        amount: json['amount'] as int? ?? 0,
        receiptId: json['receiptId'] as String?,
        description: json['description'] as String? ?? '',
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class UserProfile {
  UserProfile({
    required this.name,
    required this.email,
    required this.referralCode,
    required this.paypalEmail,
    required this.joinDate,
    required this.totalPoints,
  });

  final String name;
  final String email;
  final String referralCode;
  final String paypalEmail;
  final DateTime joinDate;
  final int totalPoints;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'referralCode': referralCode,
        'paypalEmail': paypalEmail,
        'joinDate': joinDate.toIso8601String(),
        'totalPoints': totalPoints,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'User',
        email: json['email'] as String? ?? '',
        referralCode: json['referralCode'] as String? ?? 'USER',
        paypalEmail: json['paypalEmail'] as String? ?? '',
        joinDate: DateTime.parse(
          json['joinDate'] as String? ?? DateTime.now().toIso8601String(),
        ),
        totalPoints: json['totalPoints'] as int? ?? 0,
      );

  UserProfile copyWith({
    String? name,
    String? email,
    String? referralCode,
    String? paypalEmail,
    DateTime? joinDate,
    int? totalPoints,
  }) =>
      UserProfile(
        name: name ?? this.name,
        email: email ?? this.email,
        referralCode: referralCode ?? this.referralCode,
        paypalEmail: paypalEmail ?? this.paypalEmail,
        joinDate: joinDate ?? this.joinDate,
        totalPoints: totalPoints ?? this.totalPoints,
      );
}

class RewardTier {
  const RewardTier({
    required this.label,
    required this.pointsRequired,
    required this.cashAmount,
  });

  final String label;
  final int pointsRequired;
  final double cashAmount;
}

class ParsedReceipt {
  ParsedReceipt({
    this.storeName = '',
    this.date,
    this.subtotal = 0,
    this.tax = 0,
    this.total = 0,
    this.items = const [],
    this.rawText = '',
  });

  final String storeName;
  final DateTime? date;
  final double subtotal;
  final double tax;
  final double total;
  final List<ReceiptItem> items;
  final String rawText;

  ParsedReceipt copyWith({
    String? storeName,
    DateTime? date,
    double? subtotal,
    double? tax,
    double? total,
    List<ReceiptItem>? items,
    String? rawText,
  }) =>
      ParsedReceipt(
        storeName: storeName ?? this.storeName,
        date: date ?? this.date,
        subtotal: subtotal ?? this.subtotal,
        tax: tax ?? this.tax,
        total: total ?? this.total,
        items: items ?? this.items,
        rawText: rawText ?? this.rawText,
      );
}
