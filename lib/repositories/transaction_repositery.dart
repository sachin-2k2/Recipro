import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';
import 'auth_repository.dart';

// ── Abstract Interface ────────────────────────────────────────
abstract class TransactionRepository {
  Stream<List<TransactionModel>> watchAll(String personId);
  Future<void> add(String personId, TransactionModel transaction);
  Future<void> delete(String personId, String transactionId);
}

// ── Firebase Implementation ───────────────────────────────────
class FirebaseTransactionRepository implements TransactionRepository {
  FirebaseTransactionRepository(this._firestore, this._uid);

  final FirebaseFirestore _firestore;
  final String _uid;

  // path: users/{uid}/persons/{personId}/transactions
  CollectionReference<Map<String, dynamic>> _col(String personId) =>
      _firestore
          .collection('users')
          .doc(_uid)
          .collection('persons')
          .doc(personId)
          .collection('transactions');

  @override
  Stream<List<TransactionModel>> watchAll(String personId) {
    return _col(personId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                TransactionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> add(String personId, TransactionModel transaction) async {
    await _col(personId).add(transaction.toMap());
  }

  @override
  Future<void> delete(String personId, String transactionId) async {
    await _col(personId).doc(transactionId).delete();
  }
}

// ── Riverpod Provider ─────────────────────────────────────────
final transactionRepositoryProvider =
    Provider<TransactionRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final uid = authRepo.currentUser?.uid;

  if (uid == null) throw Exception('User Not Logged In');

  return FirebaseTransactionRepository(
    FirebaseFirestore.instance,
    uid,
  );
});