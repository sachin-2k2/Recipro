import 'package:expense/widgets/custom_text_field_.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../core/app_theme.dart';
import '../../models/person_model.dart';
import '../../viewmodels/add_person_viewmodel.dart';

import '../../widgets/primary_button.dart';

class AddPersonView extends ConsumerWidget {
  const AddPersonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(addPersonViewModelProvider);
    final vm = ref.read(addPersonViewModelProvider.notifier);

    // listen for success or error
    ref.listen(addPersonViewModelProvider, (_, next) {
      if (next.status == AddPersonStatus.success) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Record saved successfully!'),
              backgroundColor: AppTheme.green,
            ),
          );
        Navigator.of(context).pop();
        vm.resetStatus();
      }
      if (next.status == AddPersonStatus.error &&
          next.errorMessage != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              backgroundColor: Colors.redAccent,
            ),
          );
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
                      'Add Record',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

              const SizedBox(height: 8),

              // ── Form ──────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: vm.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // ── RECEIVE / PAY toggle ─────────────────
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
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
                              // RECEIVE button
                              Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      vm.setType(TransactionType.receive),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                      color: state.selectedType ==
                                              TransactionType.receive
                                          ? AppTheme.green
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.arrow_downward_rounded,
                                          size: 18,
                                          color: state.selectedType ==
                                                  TransactionType.receive
                                              ? Colors.white
                                              : AppTheme.textGrey,
                                        ),
                                        const SizedBox(width: 6),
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

                              // PAY button
                              Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      vm.setType(TransactionType.pay),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                      color: state.selectedType ==
                                              TransactionType.pay
                                          ? Colors.redAccent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.arrow_upward_rounded,
                                          size: 18,
                                          color: state.selectedType ==
                                                  TransactionType.pay
                                              ? Colors.white
                                              : AppTheme.textGrey,
                                        ),
                                        const SizedBox(width: 6),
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
                        ).animate().fadeIn(delay: 100.ms),

                        const Gap(20),

                        // ── Name ────────────────────────────────
                        CustomTextField(
                          controller: vm.nameController,
                          label: 'Full Name',
                          hint: 'e.g. Arjun Menon',
                          prefixIcon: Icons.person_outline,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

                        const Gap(16),

                        // ── House Name ──────────────────────────
                        CustomTextField(
                          controller: vm.houseNameController,
                          label: 'House Name',
                          hint: 'e.g. Sreelakshmi Bhavan',
                          prefixIcon: Icons.home_outlined,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'House name is required';
                            }
                            return null;
                          },
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

                        const Gap(16),

                        // ── Phone (optional) ─────────────────────
                        CustomTextField(
                          controller: vm.phoneController,
                          label: 'Phone Number (Optional)',
                          hint: 'e.g. 9876543210',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (v) {
                            // optional — only validate if something is entered
                            if (v != null &&
                                v.trim().isNotEmpty &&
                                v.trim().length < 10) {
                              return 'Enter a valid 10 digit number';
                            }
                            return null;
                          },
                        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

                        const Gap(16),

                        // ── Amount ───────────────────────────────
                        CustomTextField(
                          controller: vm.amountController,
                          label: 'Amount (₹)',
                          hint: 'e.g. 5000',
                          prefixIcon: Icons.currency_rupee_rounded,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'),
                            ),
                          ],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Amount is required';
                            }
                            final parsed = double.tryParse(v.trim());
                            if (parsed == null || parsed < 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

                        const Gap(32),

                        // ── Save button ──────────────────────────
                        PrimaryButton(
                          label: 'Save Record',
                          isLoading: state.isLoading,
                          onPressed: () => vm.submit(),
                        ).animate().fadeIn(delay: 600.ms),

                        const Gap(24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}