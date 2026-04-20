import 'package:expense/repositories/transaction_repositery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/person_model.dart';
import '../models/transaction_model.dart';


// ── Transactions stream per person ────────────────────────────
final transactionsStreamProvider =
    StreamProvider.family<List<TransactionModel>, String>((ref, personId) {
  final repo = ref.watch(transactionRepositoryProvider);
  return repo.watchAll(personId);
});

// ── Balance calculation per person ────────────────────────────
final balanceProvider =
    Provider.family<AsyncValue<_BalanceResult>, String>((ref, personId) {
  final transactionsAsync =
      ref.watch(transactionsStreamProvider(personId));

  return transactionsAsync.when(
    data: (transactions) {
      double totalReceive = 0;
      double totalPay = 0;

      for (final t in transactions) {
        if (t.note == 'Initial amount') {
          // This is the starting debt/credit
          // If I "Have to Receive", it means I lent them money (Paid).
          if (t.type == TransactionType.receive) {
            totalPay += t.amount;
          } else {
            // If I "Have to Pay", it means I borrowed money from them (Received).
            totalReceive += t.amount;
          }
        } else {
          // These are actual payments made/received
          if (t.type == TransactionType.receive) {
             totalReceive += t.amount;
          } else {
             totalPay += t.amount;
          }
        }
      }

      // Balance = total I received - total I paid
      final balance = totalReceive - totalPay;

      return AsyncData(_BalanceResult(
        totalReceive: totalReceive,
        totalPay: totalPay,
        balance: balance,
        // if balance >= 0 (I received more than I paid), I owe them (To Pay).
        // if balance < 0 (I paid more than I received), they owe me (To Receive).
        balanceType: balance >= 0
            ? TransactionType.pay
            : TransactionType.receive,
      ));
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

// ── Balance Result model ──────────────────────────────────────
class _BalanceResult {
  final double totalReceive;
  final double totalPay;
  final double balance;
  final TransactionType balanceType;

  const _BalanceResult({
    required this.totalReceive,
    required this.totalPay,
    required this.balance,
    required this.balanceType,
  });
}

// ── Detail State ──────────────────────────────────────────────
enum DetailStatus { idle, loading, success, error }

class DetailState {
  final DetailStatus status;
  final String? errorMessage;
  final TransactionType selectedType;

  const DetailState({
    this.status = DetailStatus.idle,
    this.errorMessage,
    this.selectedType = TransactionType.receive,
  });

  bool get isLoading => status == DetailStatus.loading;

  DetailState copyWith({
    DetailStatus? status,
    String? errorMessage,
    TransactionType? selectedType,
  }) {
    return DetailState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      selectedType: selectedType ?? this.selectedType,
    );
  }
}

// ── Detail ViewModel ──────────────────────────────────────────
class DetailViewModel extends Notifier<DetailState> {
  @override
  DetailState build() => const DetailState();

  // controllers for bottom sheet form
  final amountController = TextEditingController();
  final noteController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  TransactionRepository get _repo =>
      ref.read(transactionRepositoryProvider);

  // ── Set transaction type ────────────────────────────────────
  void setType(TransactionType type) {
    state = state.copyWith(selectedType: type);
  }

  // ── Add transaction ─────────────────────────────────────────
  Future<bool> addTransaction(String personId) async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    state = state.copyWith(status: DetailStatus.loading);

    try {
      final transaction = TransactionModel(
        amount: double.parse(amountController.text.trim()),
        type: state.selectedType,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _repo.add(personId, transaction);
      _clearFields();
      state = state.copyWith(status: DetailStatus.success);
      return true;
    } on Exception catch (e) {
      state = state.copyWith(
        status: DetailStatus.error,
        errorMessage: 'Failed to save: $e',
      );
      return false;
    }
  }

  // ── Delete transaction ──────────────────────────────────────
  Future<void> deleteTransaction(
      String personId, String transactionId) async {
    try {
      await _repo.delete(personId, transactionId);
    } on Exception catch (e) {
      state = state.copyWith(
        status: DetailStatus.error,
        errorMessage: 'Failed to delete: $e',
      );
    }
  }

  // ── Reset status ────────────────────────────────────────────
  void resetStatus() => state = state.copyWith(
        status: DetailStatus.idle,
        errorMessage: null,
      );

  // ── Clear fields ────────────────────────────────────────────
  void _clearFields() {
    amountController.clear();
    noteController.clear();
    state = state.copyWith(selectedType: TransactionType.receive);
  }

  // ── Dispose ─────────────────────────────────────────────────
  void disposeControllers() {
    amountController.dispose();
    noteController.dispose();
  }
}

// ── Provider ──────────────────────────────────────────────────
final detailViewModelProvider =
    NotifierProvider<DetailViewModel, DetailState>(DetailViewModel.new);

// ── Public balance result export ──────────────────────────────
typedef BalanceResult = _BalanceResult;