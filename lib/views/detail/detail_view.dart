import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../core/app_theme.dart';
import '../../models/person_model.dart';
import '../../models/transaction_model.dart';
import '../../viewmodels/detail_viewmodel.dart';
import '../../widgets/primary_button.dart';

class DetailView extends ConsumerWidget {
  const DetailView({super.key, required this.person});
  final PersonModel person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync =
        ref.watch(transactionsStreamProvider(person.id!));
    final balanceAsync = ref.watch(balanceProvider(person.id!));
    final vm = ref.read(detailViewModelProvider.notifier);

    // listen for errors
    ref.listen(detailViewModelProvider, (_, next) {
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              backgroundColor: Colors.redAccent,
            ),
          );
        vm.resetStatus();
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ── App bar ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 24, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        size: 20,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const Text(
                      'Record Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

              // ── Scrollable content ────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    // ── Person info card ──────────────────────
                    _PersonInfoCard(person: person)
                        .animate()
                        .fadeIn(delay: 100.ms)
                        .slideY(begin: 0.1),

                    const Gap(16),

                    // ── Balance summary card ──────────────────
                    balanceAsync.when(
                      data: (balance) => _BalanceCard(balance: balance)
                          .animate()
                          .fadeIn(delay: 200.ms)
                          .slideY(begin: 0.1),
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      ),
                      error: (e, _) => Text('Error: $e'),
                    ),

                    const Gap(16),

                    // ── Add transaction button ────────────────
                    PrimaryButton(
                      label: 'Add Transaction',
                      onPressed: () =>
                          _showAddTransactionSheet(context, ref, person.id!),
                    ).animate().fadeIn(delay: 300.ms),

                    const Gap(24),

                    // ── Transaction history ───────────────────
                    const Text(
                      'Transaction History',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ).animate().fadeIn(delay: 400.ms),

                    const Gap(12),

                    transactionsAsync.when(
                      data: (transactions) {
                        if (transactions.isEmpty) {
                          return _EmptyTransactions()
                              .animate()
                              .fadeIn(delay: 500.ms);
                        }
                        return Column(
                          children: transactions
                              .asMap()
                              .entries
                              .map((entry) => _TransactionTile(
                                    transaction: entry.value,
                                    index: entry.key,
                                    onDelete: () => _confirmDelete(
                                      context,
                                      () => vm.deleteTransaction(
                                        person.id!,
                                        entry.value.id!,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      ),
                      error: (e, _) => Text('Error: $e'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Add transaction bottom sheet ──────────────────────────────
  void _showAddTransactionSheet(
      BuildContext context, WidgetRef ref, String personId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTransactionSheet(personId: personId),
    );
  }

  // ── Confirm delete dialog ─────────────────────────────────────
  void _confirmDelete(BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Person Info Card ──────────────────────────────────────────
class _PersonInfoCard extends StatelessWidget {
  const _PersonInfoCard({required this.person});
  final PersonModel person;

  @override
  Widget build(BuildContext context) {
    final hue = (person.name.hashCode % 360).abs().toDouble();
    final avatarColor =
        HSLColor.fromAHSL(1, hue, 0.55, 0.45).toColor();
    final initials = person.name
        .trim()
        .split(' ')
        .map((e) => e[0])
        .take(2)
        .join()
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // avatar
          CircleAvatar(
            radius: 30,
            backgroundColor: avatarColor,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Gap(16),

          // details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const Gap(4),
                Row(
                  children: [
                    const Icon(
                      Icons.home_outlined,
                      size: 14,
                      color: AppTheme.textGrey,
                    ),
                    const Gap(4),
                    Flexible(
                      child: Text(
                        person.houseName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textGrey,
                        ),
                      ),
                    ),
                  ],
                ),
                if (person.phoneNumber != null) ...[
                  const Gap(2),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 14,
                        color: AppTheme.textGrey,
                      ),
                      const Gap(4),
                      Text(
                        person.phoneNumber!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textGrey,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Balance Card ──────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});
  final BalanceResult balance;

  @override
  Widget build(BuildContext context) {
    final isSettled = balance.balance == 0;
    final balanceColor = isSettled
        ? AppTheme.primary
        : balance.balanceType == TransactionType.receive
            ? AppTheme.green
            : Colors.redAccent;

    final balanceLabel = isSettled
        ? 'Settled'
        : balance.balanceType == TransactionType.receive
            ? 'To Receive'
            : 'To Pay';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: balanceColor.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // total receive + total pay
          Row(
            children: [
              Expanded(
                child: _BalanceItem(
                  label: 'Total Received',
                  amount: balance.totalReceive,
                  color: AppTheme.green,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: AppTheme.divider,
              ),
              Expanded(
                child: _BalanceItem(
                  label: 'Total Paid',
                  amount: balance.totalPay,
                  color: Colors.redAccent,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),

          const Gap(16),
          const Divider(color: AppTheme.divider),
          const Gap(16),

          // balance
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Balance',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: balanceColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      balanceLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: balanceColor,
                      ),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    '₹${balance.balance.abs().toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: balanceColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  const _BalanceItem({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const Gap(8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textGrey,
          ),
        ),
        const Gap(4),
        Text(
          '₹${amount.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ── Transaction Tile ──────────────────────────────────────────
class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.index,
    required this.onDelete,
  });

  final TransactionModel transaction;
  final int index;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isReceive = transaction.type == TransactionType.receive;
    final color = isReceive ? AppTheme.green : Colors.redAccent;
    final icon = isReceive
        ? Icons.arrow_downward_rounded
        : Icons.arrow_upward_rounded;
    
    String label = isReceive ? 'Received' : 'Paid';
    if (transaction.note == 'Initial amount') {
      label = isReceive ? 'To Receive (Initial)' : 'To Pay (Initial)';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const Gap(12),

          // label + note + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                if (transaction.note != null) ...[
                  const Gap(2),
                  Text(
                    transaction.note!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
                const Gap(2),
                Text(
                  _formatDate(transaction.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),

          // amount + delete
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${transaction.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const Gap(6),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 60))
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}

// ── Add Transaction Bottom Sheet ──────────────────────────────
class _AddTransactionSheet extends ConsumerWidget {
  const _AddTransactionSheet({required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(detailViewModelProvider);
    final vm = ref.read(detailViewModelProvider.notifier);

    ref.listen(detailViewModelProvider, (_, next) {
      if (next.status == DetailStatus.success) {
        Navigator.of(context).pop();
        vm.resetStatus();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Transaction added!'),
              backgroundColor: AppTheme.green,
            ),
          );
      }
    });

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: vm.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Gap(20),

            const Text(
              'Add Transaction',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const Gap(20),

            // RECEIVE / PAY toggle
            Container(
              decoration: BoxDecoration(
                color: AppTheme.bgStart,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => vm.setType(TransactionType.receive),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: state.selectedType ==
                                  TransactionType.receive
                              ? AppTheme.green
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_downward_rounded,
                              size: 16,
                              color: state.selectedType ==
                                      TransactionType.receive
                                  ? Colors.white
                                  : AppTheme.textGrey,
                            ),
                            const Gap(6),
                            Text(
                              'Receive',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: state.selectedType ==
                                        TransactionType.receive
                                    ? Colors.white
                                    : AppTheme.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => vm.setType(TransactionType.pay),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color:
                              state.selectedType == TransactionType.pay
                                  ? Colors.redAccent
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_upward_rounded,
                              size: 16,
                              color: state.selectedType ==
                                      TransactionType.pay
                                  ? Colors.white
                                  : AppTheme.textGrey,
                            ),
                            const Gap(6),
                            Text(
                              'Pay',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: state.selectedType ==
                                        TransactionType.pay
                                    ? Colors.white
                                    : AppTheme.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(16),

            // amount field
            TextFormField(
              controller: vm.amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^\d+\.?\d{0,2}'),
                ),
              ],
              decoration: InputDecoration(
                labelText: 'Amount (₹)',
                hintText: 'e.g. 1000',
                prefixIcon: const Icon(Icons.currency_rupee_rounded),
                filled: true,
                fillColor: AppTheme.bgStart,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppTheme.primary, width: 1.5),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Amount is required';
                }
                final parsed = double.tryParse(v.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),
            const Gap(12),

            // note field (optional)
            TextFormField(
              controller: vm.noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Note (Optional)',
                hintText: 'e.g. Marriage function',
                prefixIcon: const Icon(Icons.note_outlined),
                filled: true,
                fillColor: AppTheme.bgStart,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppTheme.primary, width: 1.5),
                ),
              ),
            ),
            const Gap(24),

            // save button
            PrimaryButton(
              label: 'Save Transaction',
              isLoading: state.isLoading,
              onPressed: () => vm.addTransaction(personId),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty transactions ────────────────────────────────────────
class _EmptyTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const Gap(20),
          Icon(
            Icons.receipt_long_outlined,
            size: 54,
            color: AppTheme.textGrey.withOpacity(0.4),
          ),
          const Gap(12),
          const Text(
            'No transactions yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textGrey,
            ),
          ),
          const Gap(6),
          const Text(
            'Tap "Add Transaction" to get started',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textGrey,
            ),
          ),
          const Gap(20),
        ],
      ),
    );
  }
}