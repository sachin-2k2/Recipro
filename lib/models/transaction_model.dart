import 'person_model.dart';

class TransactionModel {
  final String? id;
  final double amount;
  final TransactionType type;
  final String? note;
  final DateTime createdAt;

  TransactionModel({
    this.id,
    required this.amount,
    required this.type,
    this.note,
    required this.createdAt,
  });

  // ── Copy with ────────────────────────────────────────────────
  TransactionModel copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    String? note,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ── To Firestore ─────────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'type': type.name,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ── From Firestore ───────────────────────────────────────────
  factory TransactionModel.fromMap(
      Map<String, dynamic> map, String docId) {
    return TransactionModel(
      id: docId,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] == 'pay'
          ? TransactionType.pay
          : TransactionType.receive,
      note: map['note'] as String?,
      createdAt: DateTime.tryParse(
            map['createdAt'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }
}