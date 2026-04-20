import 'package:expense/models/transaction_model.dart';
import 'package:expense/repositories/transaction_repositery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/person_model.dart';
import '../repositories/person_repository.dart';

// ── Add Person Status ─────────────────────────────────────────
enum AddPersonStatus { idle, loading, success, error }

// ── Add Person State ──────────────────────────────────────────
class AddPersonState {
  final AddPersonStatus status;
  final String? errorMessage;
  final TransactionType selectedType; // ← new

  const AddPersonState({
    this.status = AddPersonStatus.idle,
    this.errorMessage,
    this.selectedType = TransactionType.receive, // ← default receive
  });

  bool get isLoading => status == AddPersonStatus.loading;

  AddPersonState copyWith({
    AddPersonStatus? status,
    String? errorMessage,
    TransactionType? selectedType,
  }) {
    return AddPersonState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      selectedType: selectedType ?? this.selectedType,
    );
  }
}

// ── Add Person ViewModel ──────────────────────────────────────
class AddPersonViewModel extends Notifier<AddPersonState> {
  @override
  AddPersonState build() => const AddPersonState();

  // Form key
  final formKey = GlobalKey<FormState>();

  // Text controllers
  final nameController = TextEditingController();
  final houseNameController = TextEditingController();
  final phoneController = TextEditingController();
  final amountController = TextEditingController();

  PersonRepository get _repo => ref.read(personRepositoryProvider);

  // ── Toggle transaction type ─────────────────────────────────
  void setType(TransactionType type) {
    state = state.copyWith(selectedType: type);
  }

  // ── Submit form ─────────────────────────────────────────────
Future<bool> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    state = state.copyWith(status: AddPersonStatus.loading);

    try {
      final person = PersonModel(
        name: nameController.text.trim(),
        houseName: houseNameController.text.trim(),
        phoneNumber: phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
        amount: double.parse(amountController.text.trim()),
        type: state.selectedType,
        createdAt: DateTime.now(),
      );

      // Step 1 — save person and get the document id
      final personId = await _repo.add(person);

      // Step 2 — save initial amount as first transaction
      final transactionRepo = ref.read(transactionRepositoryProvider);
      await transactionRepo.add(
        personId,
        TransactionModel(
          amount: double.parse(amountController.text.trim()),
          type: state.selectedType,
          note: 'Initial amount',
          createdAt: DateTime.now(),
        ),
      );

      _clearFields();
      state = state.copyWith(status: AddPersonStatus.success);
      return true;
    } on Exception catch (e) {
      state = state.copyWith(
        status: AddPersonStatus.error,
        errorMessage: 'Failed to save: $e',
      );
      return false;
    }
  }
  // ── Reset status ────────────────────────────────────────────
  void resetStatus() => state = state.copyWith(
        status: AddPersonStatus.idle,
        errorMessage: null,
      );

  // ── Clear fields ────────────────────────────────────────────
  void _clearFields() {
    nameController.clear();
    houseNameController.clear();
    phoneController.clear();
    amountController.clear();
    state = state.copyWith(selectedType: TransactionType.receive);
  }

  // ── Dispose controllers ─────────────────────────────────────
  void disposeControllers() {
    nameController.dispose();
    houseNameController.dispose();
    phoneController.dispose();
    amountController.dispose();
  }
}

// ── Provider ──────────────────────────────────────────────────
final addPersonViewModelProvider =
    NotifierProvider<AddPersonViewModel, AddPersonState>(
  AddPersonViewModel.new,
);