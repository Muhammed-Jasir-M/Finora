import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/edit_transaction_screen.dart';
import 'package:finora/features/transactions/view/widgets/transaction_detail_widgets.dart';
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
    useSafeArea: true,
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
    final isTransfer = transaction.type == TransactionType.transfer;
    final isIncome = transaction.type == TransactionType.income;
    final typeColor = isTransfer
        ? MColors.primary
        : (isIncome ? MColors.incomeGreen : MColors.expenseRed);
    final typeLabel = isTransfer
        ? 'Transfer'
        : (isIncome ? 'Income' : 'Expense');
    final typeIcon = isTransfer
        ? Icons.swap_horiz_rounded
        : (isIncome
            ? Icons.arrow_downward_rounded
            : Icons.arrow_upward_rounded);
    final symbol = CurrencyScope.of(context);
    final receiptFile = ReceiptStorage().fileAt(transaction.receiptPath);
    final categoryColor = Color(transaction.category.color);

    String? accountDisplay;
    final accState = context.watch<AccountBloc>().state;
    if (accState is AccountLoaded && accState.accounts.isNotEmpty) {
      final fromName = accState.accounts
          .where((a) =>
              a.id == (transaction.accountId ?? accState.defaultAccountId))
          .firstOrNull
          ?.name;
      if (isTransfer) {
        final toName = accState.accounts
            .where((a) => a.id == transaction.toAccountId)
            .firstOrNull
            ?.name;
        if (fromName != null && toName != null) {
          accountDisplay = '$fromName → $toName';
        }
      } else {
        accountDisplay = fromName;
      }
    }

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
                        color: typeColor
                            .withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            typeIcon,
                            size: 14,
                            color: typeColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            typeLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: typeColor,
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
                      TransactionDetailMetadataRow(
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
                            color: typeColor,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: typeColor
                                .withValues(alpha: isDark ? 0.20 : 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isTransfer ? 'TR' : (isIncome ? 'CR' : 'DR'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: typeColor,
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
                      TransactionDetailMetadataRow(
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
                      TransactionDetailMetadataRow(
                        icon: Icons.access_time_rounded,
                        iconColor: MColors.primary,
                        label: 'Time',
                        value:
                            DateFormat('hh:mm a').format(transaction.dateTime),
                        isDark: isDark,
                      ),
                      if (accountDisplay != null) ...[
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
                        TransactionDetailMetadataRow(
                          icon: isTransfer
                              ? Icons.swap_horiz_rounded
                              : Icons.account_balance_wallet_outlined,
                          iconColor: MColors.primary,
                          label: isTransfer ? 'Transfer' : 'Account',
                          value: accountDisplay,
                          isDark: isDark,
                        ),
                      ],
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
                        ...() {
                          final urls = _extractUrls(transaction.note);
                          if (urls.isEmpty) return const <Widget>[];
                          return [
                            const SizedBox(height: MSizes.sm),
                            Wrap(
                              spacing: MSizes.xs,
                              runSpacing: MSizes.xs,
                              children: urls
                                  .map(
                                    (url) => InkWell(
                                      onTap: () => _openUrl(context, url),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: MColors.primary
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: MColors.primary
                                                .withValues(alpha: 0.3),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.link_rounded,
                                              size: 14,
                                              color: MColors.primary,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                url,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: MColors.primary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.open_in_new_rounded,
                                              size: 13,
                                              color: MColors.primary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ];
                        }(),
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
                child: TransactionDetailActionButton(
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
                child: TransactionDetailActionButton(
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

  static final _urlRegex = RegExp(
    r'https?://[^\s]+',
    caseSensitive: false,
  );

  List<String> _extractUrls(String text) {
    final seen = <String>{};
    final result = <String>[];
    for (final match in _urlRegex.allMatches(text)) {
      var url = match.group(0) ?? '';
      url = url.replaceAll(RegExp(r'[.,);:!?]+$'), '');
      if (url.isNotEmpty && seen.add(url)) {
        result.add(url);
      }
    }
    return result;
  }

  Future<void> _openUrl(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      MHelperFunctions.showSnackBar(
        message: 'Could not open link',
        context: context,
        title: 'Error',
        bgColor: MColors.expenseRed,
        icon: Icons.error_outline,
      );
    }
  }
}

