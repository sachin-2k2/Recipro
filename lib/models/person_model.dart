enum TransactionType { receive, pay }

class PersonModel {
  final String? id;
  final String name;
  final String houseName;
  final String? phoneNumber;    // ← now optional
  final double amount;
  final TransactionType type;   // ← new field
  final DateTime createdAt;

  PersonModel({
    this.id,
    required this.name,
    required this.houseName,
    this.phoneNumber,            // ← not required
    required this.amount,
    required this.type,
    required this.createdAt,
  });

  // ── Copy with ────────────────────────────────────────────────
  PersonModel copyWith({
    String? id,
    String? name,
    String? houseName,
    String? phoneNumber,
    double? amount,
    TransactionType? type,
    DateTime? createdAt,
  }) {
    return PersonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      houseName: houseName ?? this.houseName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ── To Firestore ─────────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'houseName': houseName,
      'phoneNumber': phoneNumber,
      'amount': amount,
      'type': type.name,         // saves as "receive" or "pay"
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ── From Firestore ───────────────────────────────────────────
  factory PersonModel.fromMap(Map<String, dynamic> map, String docId) {
    return PersonModel(
      id: docId,
      name: map['name'] as String? ?? '',
      houseName: map['houseName'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] == 'pay'
          ? TransactionType.pay
          : TransactionType.receive,
      createdAt: DateTime.tryParse(
            map['createdAt'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }
}