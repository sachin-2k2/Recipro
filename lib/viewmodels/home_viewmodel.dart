import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/person_model.dart';
import '../repositories/person_repository.dart';
import 'detail_viewmodel.dart';

// ── Search Query Provider ─────────────────────────────────────
final searchQueryProvider = StateProvider<String>((ref) => '');

// ── Filter Type ───────────────────────────────────────────────
enum FilterType { all, receive, pay, settled }

final filterTypeProvider = StateProvider<FilterType>((ref) => FilterType.all);

// ── All Persons Stream ────────────────────────────────────────
final allPersonsStreamProvider = StreamProvider<List<PersonModel>>((ref) {
  final repo = ref.watch(personRepositoryProvider);
  return repo.watchAll();
});

// ── Filtered Persons ──────────────────────────────────────────
final filteredPersonsProvider = Provider<AsyncValue<List<PersonModel>>>((ref) {
  final allPersonsAsync = ref.watch(allPersonsStreamProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(filterTypeProvider);

  return allPersonsAsync.when(
    data: (persons) {
      List<PersonModel> result = persons;

      // apply search
      if (query.isNotEmpty) {
        result = result.where((p) {
          return p.name.toLowerCase().contains(query) ||
              p.houseName.toLowerCase().contains(query);
        }).toList();
      }

      // apply filter based on balance
      if (filter != FilterType.all) {
        result = result.where((p) {
          final balanceAsync = ref.watch(balanceProvider(p.id!));
          return balanceAsync.when(
            data: (balance) {
              switch (filter) {
                case FilterType.receive:
                  return balance.balanceType == TransactionType.receive &&
                      balance.balance != 0;
                case FilterType.pay:
                  return balance.balanceType == TransactionType.pay &&
                      balance.balance != 0;
                case FilterType.settled:
                  return balance.balance == 0;
                default:
                  return true;
              }
            },
            loading: () => true,
            error: (_, __) => true,
          );
        }).toList();
      }

      return AsyncData(result);
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

// ── Total Receive Amount ──────────────────────────────────────
final totalReceiveProvider = Provider<AsyncValue<double>>((ref) {
  final allPersonsAsync = ref.watch(allPersonsStreamProvider);
  return allPersonsAsync.when(
    data: (persons) {
      double total = 0;
      bool isAnyLoading = false;
      for (final p in persons) {
        final balanceAsync = ref.watch(balanceProvider(p.id!));
        balanceAsync.when(
          data: (val) {
            if (val.balanceType == TransactionType.receive) {
              total += val.balance.abs();
            }
          },
          loading: () => isAnyLoading = true,
          error: (_, __) {},
        );
      }
      if (isAnyLoading) return const AsyncLoading();
      return AsyncData(total);
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

// ── Total Pay Amount ──────────────────────────────────────────
final totalPayProvider = Provider<AsyncValue<double>>((ref) {
  final allPersonsAsync = ref.watch(allPersonsStreamProvider);
  return allPersonsAsync.when(
    data: (persons) {
      double total = 0;
      bool isAnyLoading = false;
      for (final p in persons) {
        final balanceAsync = ref.watch(balanceProvider(p.id!));
        balanceAsync.when(
          data: (val) {
            if (val.balanceType == TransactionType.pay) {
              total += val.balance.abs();
            }
          },
          loading: () => isAnyLoading = true,
          error: (_, __) {},
        );
      }
      if (isAnyLoading) return const AsyncLoading();
      return AsyncData(total);
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

// ── Home State ────────────────────────────────────────────────
class HomeState {
  final bool isLoading;
  final String? errorMessage;

  const HomeState({
    this.isLoading = false,
    this.errorMessage,
  });

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

// ── Home ViewModel ────────────────────────────────────────────
class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() => const HomeState();

  PersonRepository get _repo => ref.read(personRepositoryProvider);

  // ── Delete person ───────────────────────────────────────────
  Future<void> deletePerson(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repo.delete(id);
      state = state.copyWith(isLoading: false);
    } on Exception catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to delete: $e',
      );
    }
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}

// ── Provider ──────────────────────────────────────────────────
final homeViewModelProvider =
    NotifierProvider<HomeViewModel, HomeState>(HomeViewModel.new);