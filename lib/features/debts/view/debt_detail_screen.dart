import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/debts/view/add_debt_screen.dart';
import 'package:finora/features/debts/widgets/record_settlement_sheet.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';

class DebtDetailScreen extends StatelessWidget {
  const DebtDetailScreen({super.key, required this.debtId});

  final String debtId;

  DebtModel? _findDebt(DebtState state) {
    if (state is DebtLoaded) {
      final match = state.debts.where((d) => d.id == debtId).toList();
      return match.isNotEmpty ? match.first : null;
    }
    if (state is DebtSuccess) {
      final match = state.debts.where((d) => d.id == debtId).toList();
      return match.isNotEmpty ? match.first : null;
    }
    return null;
  }

  Future<void> _confirmDeleteDebt(BuildContext context, DebtModel debt) async {
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Delete this debt record?',
      message:
          'Delete debt with ${debt.personName}? Any linked transactions created for this debt can also be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    context.read<DebtBloc>().add(
          DeleteDebt(
            debtId: debt.id,
            deleteLinkedTransactions: true,
          ),
        );
    Navigator.pop(context);
  }

  Future<void> _confirmDeleteSettlement(
    BuildContext context,
    DebtModel debt,
    String settlementId,
  ) async {
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Delete payment record?',
      message: 'This will restore the remaining balance on this debt.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    context.read<DebtBloc>().add(
          DeleteSettlement(
            debtId: debt.id,
            settlementId: settlementId,
            deleteLinkedTransaction: true,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);

    return BlocConsumer<DebtBloc, DebtState>(
      listener: (context, state) {
        if (state is DebtError) {
          MHelperFunctions.showSnackBar(
            message: state.message,
            context: context,
            title: 'Error',
            bgColor: Colors.red,
            icon: Icons.error,
          );
        } else if (state is DebtSuccess) {
          MHelperFunctions.showSnackBar(
            message: state.message,
            context: context,
            title: 'Success',
            bgColor: Colors.green,
            icon: Icons.check_circle,
          );
        }
      },
      builder: (context, state) {
        final debt = _findDebt(state);

        if (debt == null) {
          return Scaffold(
            appBar: const MAppBar(showBackArrow: true),
            body: const Center(child: Text('Debt record not found')),
          );
        }

        final isLent = debt.type == DebtType.lent;
        final accentColor = isLent ? Colors.green : Colors.redAccent;
        final isSettled = debt.isSettled || debt.remainingAmount <= 0;

        return Scaffold(
          appBar: MAppBar(
            showBackArrow: true,
            title: Text(
              debt.capitalizedPersonName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit debt',
                onPressed: () {
                  MHelperFunctions.navigateToScreen(
                    context,
                    AddDebtScreen(debt: debt),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Delete debt',
                onPressed: () => _confirmDeleteDebt(context, debt),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(MSizes.defaultSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(MSizes.defaultSpace),
                  decoration: BoxDecoration(
                    color: isDark ? MColors.cardDark : MColors.cardLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? MColors.outline.withValues(alpha: 0.20)
                          : MColors.outline.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              debt.type.label,
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          if (isSettled)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.check_circle,
                                      size: 14, color: Colors.green),
                                  SizedBox(width: 4),
                                  Text(
                                    'Fully Settled',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: MSizes.md),
                      Text(
                        isSettled ? 'Total Settled' : 'Remaining Balance',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withValues(alpha: 0.7),
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        MoneyFormat.amount(
                          isSettled ? debt.totalAmount : debt.remainingAmount,
                          symbol,
                          decimals: 0,
                        ),
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isSettled ? Colors.green : accentColor,
                                  letterSpacing: -1,
                                ),
                      ),
                      const SizedBox(height: MSizes.md),
                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: debt.progress,
                          minHeight: 8,
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.06),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(accentColor),
                        ),
                      ),
                      const SizedBox(height: MSizes.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Paid: ${MoneyFormat.amount(debt.paidAmount, symbol, decimals: 0)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                          Text(
                            'Total: ${MoneyFormat.amount(debt.totalAmount, symbol, decimals: 0)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: MSizes.spaceBtwSections),
                // Details Card
                Text(
                  'Details',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: MSizes.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(MSizes.md),
                  decoration: BoxDecoration(
                    color: isDark ? MColors.cardDark : MColors.cardLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? MColors.outline.withValues(alpha: 0.18)
                          : MColors.outline.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        label: 'Recorded On',
                        value: MHelperFunctions.formatDate(debt.date),
                      ),
                      const Divider(height: 20),
                      _DetailRow(
                        label: 'Due Date',
                        value: debt.dueDate != null
                            ? MHelperFunctions.formatDate(debt.dueDate!)
                            : 'Not set',
                        valueColor: debt.isOverdue ? Colors.red : null,
                        trailingBadge: debt.isOverdue
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'OVERDUE',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      if (debt.note.isNotEmpty) ...[
                        const Divider(height: 20),
                        _DetailRow(
                          label: 'Reason / Note',
                          value: debt.note,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: MSizes.spaceBtwSections),
                // Payment Timeline
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Payment History (${debt.settlements.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (!isSettled)
                      TextButton.icon(
                        onPressed: () {
                          showRecordSettlementSheet(context, debt: debt);
                        },
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Payment'),
                      ),
                  ],
                ),
                const SizedBox(height: MSizes.sm),
                if (debt.settlements.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(MSizes.lg),
                    decoration: BoxDecoration(
                      color: isDark ? MColors.cardDark : MColors.cardLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? MColors.outline.withValues(alpha: 0.15)
                            : MColors.outline.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 36,
                            color: Colors.grey.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: MSizes.sm),
                          Text(
                            'No payments recorded yet',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...debt.settlements.reversed.map((stl) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: MSizes.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: MSizes.md,
                        vertical: MSizes.sm + 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? MColors.cardDark : MColors.cardLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? MColors.outline.withValues(alpha: 0.15)
                              : MColors.outline.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_downward_rounded,
                              size: 16,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: MSizes.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  MoneyFormat.amount(stl.amount, symbol,
                                      decimals: 0),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                ),
                                Text(
                                  stl.note.isNotEmpty
                                      ? '${MHelperFunctions.formatDate(stl.date)} • ${stl.note}'
                                      : MHelperFunctions.formatDate(stl.date),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 11,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.color
                                            ?.withValues(alpha: 0.65),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            tooltip: 'Delete payment',
                            onPressed: () => _confirmDeleteSettlement(
                              context,
                              debt,
                              stl.id,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: MSizes.spaceBtwSections),
                if (!isSettled)
                  MButton(
                    icon: Icons.payments_outlined,
                    btnTitle: 'Record Payment',
                    width: double.infinity,
                    height: 50,
                    onTap: () => showRecordSettlementSheet(context, debt: debt),
                  ),
                const SizedBox(height: MSizes.spaceBtwSections),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.trailingBadge,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailingBadge;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withValues(alpha: 0.7),
              ),
        ),
        Row(
          children: [
            if (trailingBadge != null) ...[
              trailingBadge!,
              const SizedBox(width: 6),
            ],
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}
