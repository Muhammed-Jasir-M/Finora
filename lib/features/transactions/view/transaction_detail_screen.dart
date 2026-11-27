import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/edit_transaction_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/receipt_attachment_field.dart';
import 'package:finora/core/storage/receipt_storage.dart';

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
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
          return _TransactionDetailBody(
            transaction: current,
            isBottomSheet: isBottomSheet,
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

    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        MSizes.defaultSpace,
        MSizes.sm,
        MSizes.defaultSpace,
        MSizes.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(MSizes.defaultSpace),
            decoration: BoxDecoration(
              color: isDark ? MColors.cardDark : MColors.cardLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? MColors.darkBorder : MColors.lightBorder,
                width: 1.0,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Color(transaction.category.color),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    getCategoryIcon(transaction.category.iconIndex),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: MSizes.md),
                Text(
                  transaction.category.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: MSizes.sm),
                Text(
                  MoneyFormat.signed(
                    transaction.amount,
                    symbol,
                    isIncome: isIncome,
                  ),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: isIncome
                            ? MColors.incomeGreen
                            : MColors.expenseRed,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: MSizes.xs),
                Text(
                  transaction.type.name.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: subtitleColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: MSizes.spaceBtwSections),
          _DetailRow(
            label: 'Date',
            value: MHelperFunctions.formatDate(transaction.dateTime),
            labelColor: subtitleColor,
          ),
          _DetailRow(
            label: 'Time',
            value: MHelperFunctions.formatTime(transaction.dateTime),
            labelColor: subtitleColor,
          ),
          if (transaction.note.isNotEmpty)
            _DetailRow(
              label: 'Note',
              value: transaction.note,
              labelColor: subtitleColor,
            ),
          if (receiptFile != null) ...[
            const SizedBox(height: MSizes.sm),
            Text(
              'Photo',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: subtitleColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: MSizes.sm),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => openReceiptPreview(context, receiptFile.path),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? MColors.darkBorder : MColors.lightBorder,
                      width: 1.0,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      receiptFile,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: MSizes.spaceBtwSections),
          Row(
            children: [
              Expanded(
                child: MButton(
                  btnTitle: 'Edit',
                  width: double.infinity,
                  height: 48,
                  onTap: () {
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
              Expanded(
                child: MButton(
                  btnTitle: 'Delete',
                  width: double.infinity,
                  height: 48,
                  onTap: () => _confirmDeleteTransaction(context, transaction),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (isBottomSheet) {
      return content;
    }

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          'Transaction Details',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: content,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.labelColor,
  });

  final String label;
  final String value;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MSizes.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
