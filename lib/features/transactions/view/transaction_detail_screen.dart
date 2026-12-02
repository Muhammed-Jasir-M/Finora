import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/edit_transaction_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/receipt_attachment_field.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context,
  TransactionModel transaction,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return BlocProvider.value(
        value: context.read<TransactionBloc>(),
        child: FractionallySizedBox(
          heightFactor: 0.85,
          child: TransactionDetailScreen(
            transaction: transaction,
            isBottomSheet: true,
          ),
        ),
      );
    },
  );
}

Future<void> _confirmDeleteTransaction(
  BuildContext context,
  TransactionModel transaction,
) async {
  final confirmed = await MConfirmDialog.show(
    context: context,
    title: 'Delete transaction?',
    message: 'This action cannot be undone.',
    confirmLabel: 'Delete',
    isDestructive: true,
  );
  if (!confirmed || !context.mounted) return;
  context.read<TransactionBloc>().add(DeleteTransaction(transaction));
}

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transaction,
    this.isBottomSheet = false,
  });

  final TransactionModel transaction;
  final bool isBottomSheet;

  TransactionModel _resolveTransaction(TransactionState state) {
    final transactions = switch (state) {
      TransactionLoaded(:final transactions) => transactions,
      TransactionSuccess(:final transactions) => transactions,
      _ => null,
    };

    if (transactions == null) return transaction;

    for (final item in transactions) {
      if (item.tId == transaction.tId) return item;
    }
    return transaction;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionError) {
          MHelperFunctions.showSnackBar(
            message: state.message,
            context: context,
            title: 'Error',
            bgColor: Colors.red,
            icon: Icons.error,
          );
        } else if (state is TransactionSuccess) {
          MHelperFunctions.showSnackBar(
            message: state.message,
            context: context,
            title: 'Success',
            bgColor: Colors.green,
            icon: Icons.check_circle,
          );
          if (state.message.contains('deleted')) {
            Navigator.pop(context);
          }
        }
      },
      child: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          final current = _resolveTransaction(state);
          final body = _TransactionDetailBody(
            transaction: current,
            isBottomSheet: isBottomSheet,
          );

          if (isBottomSheet) {
            return body;
          }

          return Scaffold(
            appBar: MAppBar(
              showBackArrow: true,
              title: Text(
                'Transaction Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            body: SafeArea(child: body),
          );
        },
      ),
    );
  }
}

class _TransactionDetailBody extends StatelessWidget {
  const _TransactionDetailBody({
    required this.transaction,
    this.isBottomSheet = false,
  });

  final TransactionModel transaction;
  final bool isBottomSheet;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final subtitleColor = isDark ? const Color(0xFF9E9E9E) : MColors.darkerGrey;
    final isIncome = transaction.type == TransactionType.income;
    final symbol = CurrencyScope.of(context);
    final receiptFile = ReceiptStorage().fileAt(transaction.receiptPath);
    final categoryColor = Color(transaction.category.color);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              MSizes.defaultSpace,
              MSizes.sm,
              MSizes.defaultSpace,
              MSizes.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Tags Row (Planora-style Type pill + Category pill with category icon)
                Row(
                  children: [
                    // Tag 1: Status / Type Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isIncome
                            ? MColors.incomeGreen
                                .withValues(alpha: isDark ? 0.22 : 0.12)
                            : MColors.expenseRed
                                .withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isIncome
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                            size: 14,
                            color: isIncome
                                ? MColors.incomeGreen
                                : MColors.expenseRed,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isIncome ? 'Income' : 'Expense',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isIncome
                                  ? MColors.incomeGreen
                                  : MColors.expenseRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Tag 2: Category Pill with Category Icon
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? MColors.darkSurfaceSubtle
                            : MColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              isDark ? MColors.darkBorder : MColors.lightBorder,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            getCategoryIcon(transaction.category.iconIndex),
                            size: 13,
                            color: categoryColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            transaction.category.title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? MColors.white : MColors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MSizes.spaceBtwSections / 1.5),

                // 2. Prominent Category Avatar beside Title & Note
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: categoryColor.withValues(alpha: 0.35),
                          width: 1.0,
                        ),
                      ),
                      child: Icon(
                        getCategoryIcon(transaction.category.iconIndex),
                        color: categoryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.category.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.3,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            transaction.note.isNotEmpty
                                ? transaction.note
                                : (isIncome
                                    ? 'Income Source'
                                    : 'Expense Category'),
                            style: TextStyle(
                              fontSize: 13,
                              color: subtitleColor,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MSizes.spaceBtwSections / 1.2),

                // 3. Unified Grouped Metadata Card (Divided rows for Amount, Date with day of week, Time)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(MSizes.md),
                  decoration: BoxDecoration(
                    color: isDark ? MColors.cardDark : MColors.cardLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? MColors.darkBorder : MColors.lightBorder,
                      width: 0.8,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Amount Item
                      _PlanoraMetadataRow(
                        icon: Icons.payments_outlined,
                        iconColor:
                            isIncome ? MColors.incomeGreen : MColors.expenseRed,
                        label: 'Amount',
                        value: MoneyFormat.signed(
                          transaction.amount,
                          symbol,
                          isIncome: isIncome,
                        ),
                        valueStyle: MoneyFormat.tabularStyle(
                          TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isIncome
                                ? MColors.incomeGreen
                                : MColors.expenseRed,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isIncome
                                ? MColors.incomeGreen
                                    .withValues(alpha: isDark ? 0.20 : 0.12)
                                : MColors.expenseRed
                                    .withValues(alpha: isDark ? 0.20 : 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isIncome ? 'CR' : 'DR',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isIncome
                                  ? MColors.incomeGreen
                                  : MColors.expenseRed,
                            ),
                          ),
                        ),
                        isDark: isDark,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          thickness: 0.8,
                          color: isDark
                              ? MColors.darkDivider
                              : MColors.lightDivider,
                        ),
                      ),

                      // Date Item (with Day of Week)
                      _PlanoraMetadataRow(
                        icon: Icons.calendar_today_outlined,
                        iconColor: MColors.primary,
                        label: 'Date',
                        value: DateFormat('EEEE, d MMMM yyyy')
                            .format(transaction.dateTime),
                        isDark: isDark,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          thickness: 0.8,
                          color: isDark
                              ? MColors.darkDivider
                              : MColors.lightDivider,
                        ),
                      ),

                      // Time Item
                      _PlanoraMetadataRow(
                        icon: Icons.access_time_rounded,
                        iconColor: MColors.primary,
                        label: 'Time',
                        value:
                            DateFormat('hh:mm a').format(transaction.dateTime),
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),

                // 4. Memo / Note Box (only shown if a note is entered)
                if (transaction.note.isNotEmpty) ...[
                  const SizedBox(height: MSizes.spaceBtwItems),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(MSizes.md),
                    decoration: BoxDecoration(
                      color: isDark ? MColors.cardDark : MColors.cardLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isDark ? MColors.darkBorder : MColors.lightBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: 16,
                              color: subtitleColor,
                            ),
                            const SizedBox(width: MSizes.xs + 2),
                            Text(
                              'Note',
                              style: TextStyle(
                                fontSize: 12,
                                color: subtitleColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: MSizes.xs + 4),
                        Text(
                          transaction.note,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: isDark ? MColors.white : MColors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // 5. Receipt Photo Attachment Card (if present)
                if (receiptFile != null) ...[
                  const SizedBox(height: MSizes.spaceBtwItems),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? MColors.cardDark : MColors.cardLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isDark ? MColors.darkBorder : MColors.lightBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            MSizes.md,
                            MSizes.sm + 4,
                            MSizes.md,
                            MSizes.sm,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 16,
                                    color: subtitleColor,
                                  ),
                                  const SizedBox(width: MSizes.xs + 2),
                                  Text(
                                    'Receipt Photo',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: subtitleColor,
                                    ),
                                  ),
                                ],
                              ),
                              const Text(
                                'Tap to preview',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: MColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () =>
                              openReceiptPreview(context, receiptFile.path),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(16),
                            ),
                            child: Image.file(
                              receiptFile,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // 6. Planora Bottom Buttons Row
        Container(
          padding: EdgeInsets.fromLTRB(
            MSizes.defaultSpace,
            MSizes.sm,
            MSizes.defaultSpace,
            isBottomSheet ? MSizes.lg : MSizes.md,
          ),
          decoration: BoxDecoration(
            color: isDark ? MColors.cardDark : MColors.cardLight,
            border: Border(
              top: BorderSide(
                color: isDark ? MColors.darkBorder : MColors.lightBorder,
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: [
              // Edit Button (Planora style: subtle dark card with border)
              Expanded(
                child: _PlanoraActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit',
                  isDark: isDark,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (isBottomSheet) {
                      Navigator.pop(context);
                    }
                    MHelperFunctions.navigateToScreen(
                      context,
                      EditTransactionScreen(transaction: transaction),
                    );
                  },
                ),
              ),
              const SizedBox(width: MSizes.md),

              // Delete Button (Planora style: terracotta/orange text & icon)
              Expanded(
                child: _PlanoraActionButton(
                  icon: Icons.delete_outline,
                  label: 'Delete',
                  isDestructive: true,
                  isDark: isDark,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _confirmDeleteTransaction(context, transaction);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanoraMetadataRow extends StatelessWidget {
  const _PlanoraMetadataRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.isDark,
    this.valueStyle,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isDark;
  final TextStyle? valueStyle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final subtitleColor = isDark ? const Color(0xFF9E9E9E) : MColors.darkerGrey;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2836) : const Color(0xFFEDF4FB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? const Color(0xFF2B3A4F) : const Color(0xFFD4E5F7),
              width: 0.8,
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: subtitleColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: valueStyle ??
                    TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? MColors.white : MColors.black,
                    ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _PlanoraActionButton extends StatelessWidget {
  const _PlanoraActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final bg = isDark
        ? (isDestructive ? const Color(0xFF261917) : const Color(0xFF242422))
        : (isDestructive ? const Color(0xFFFDF0ED) : const Color(0xFFF4F3EF));

    final borderColor = isDark
        ? (isDestructive ? const Color(0xFF4A251E) : MColors.darkBorder)
        : (isDestructive ? const Color(0xFFF3C8BE) : MColors.lightBorder);

    final textColor = isDestructive
        ? const Color(0xFFE56942)
        : (isDark ? MColors.white : MColors.black);

    final iconColor = isDestructive
        ? const Color(0xFFE56942)
        : (isDark ? MColors.white : MColors.black);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: 0.8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: iconColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
