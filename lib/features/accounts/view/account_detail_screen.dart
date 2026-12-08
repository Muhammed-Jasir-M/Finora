import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/account_repository.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/add_account_screen.dart';
import 'package:finora/features/accounts/view/widgets/account_card.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/edit_transaction_screen.dart';
import 'package:finora/features/transactions/view/transaction_detail_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/month_picker_sheet.dart';
import 'package:finora/shared/widgets/transaction_tile.dart';

class AccountDetailScreen extends StatefulWidget {
  const AccountDetailScreen({super.key, required this.accountId});

  final String accountId;

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  late DateTime _statementMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _statementMonth = DateTime(now.year, now.month);
  }

  bool get _canGoNextMonth {
    final now = DateTime.now();
    return _statementMonth.year < now.year ||
        (_statementMonth.year == now.year && _statementMonth.month < now.month);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _statementMonth = DateTime(
        _statementMonth.year,
        _statementMonth.month + delta,
      );
    });
  }

  Future<void> _pickStatementMonth() async {
    final picked = await showMonthPickerSheet(
      context: context,
      initialMonth: _statementMonth,
    );
    if (picked != null && mounted) {
      setState(() => _statementMonth = DateTime(picked.year, picked.month));
    }
  }

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Delete Account?',
      message:
          'Delete "$name"? Existing transactions will remain and fall back to your default account.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && context.mounted) {
      context.read<AccountBloc>().add(DeleteAccount(widget.accountId));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, accountState) {
        if (accountState is! AccountLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final account = accountState.accounts
            .where((a) => a.id == widget.accountId)
            .firstOrNull;
        if (account == null) {
          return Scaffold(
            appBar: MAppBar(showBackArrow: true, title: const Text('Account')),
            body: const MEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Account not found',
            ),
          );
        }

        final balance = accountState.balanceFor(account.id);
        final canDelete = accountState.accounts.length > 1;

        return Scaffold(
          appBar: MAppBar(
            showBackArrow: true,
            title: Text(
              account.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit Account',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  MHelperFunctions.navigateToScreen(
                    context,
                    AddAccountScreen(existingAccount: account),
                  );
                },
              ),
              if (canDelete)
                IconButton(
                  tooltip: 'Delete Account',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, account.name),
                ),
            ],
          ),
          body: BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, txState) {
              final allTx = txState is TransactionLoaded
                  ? txState.transactions
                  : const <TransactionModel>[];
              final filtered = TransactionFilters(
                accountId: account.id,
                defaultAccountId: accountState.defaultAccountId,
              ).apply(List.of(allTx));

              return ListView(
                padding: const EdgeInsets.all(MSizes.md),
                children: [
                  AccountCard(account: account, balance: balance),
                  if (!account.isDefault) ...[
                    const SizedBox(height: MSizes.sm),
                    MButton(
                      icon: Icons.star_outline_rounded,
                      btnTitle: 'Set as Default Account',
                      width: double.infinity,
                      onTap: () async {
                        final confirmed = await MConfirmDialog.show(
                          context: context,
                          title: 'Set Default Account',
                          message:
                              'Make "${account.name}" your default account? New transactions and unlinked entries will default to this account.',
                          confirmLabel: 'Set Default',
                          icon: Icons.star_outline_rounded,
                        );
                        if (confirmed && context.mounted) {
                          context
                              .read<AccountBloc>()
                              .add(SetDefaultAccount(account.id));
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: MSizes.md),
                  _AccountMonthlyStatementCard(
                    account: account,
                    transactions: allTx,
                    month: _statementMonth,
                    defaultAccountId: accountState.defaultAccountId,
                    canGoNext: _canGoNextMonth,
                    onPreviousMonth: () => _shiftMonth(-1),
                    onNextMonth: () => _shiftMonth(1),
                    onPickMonth: _pickStatementMonth,
                  ),
                  const SizedBox(height: MSizes.lg),
                  Text(
                    filtered.isEmpty
                        ? 'Transactions'
                        : 'Transactions (${filtered.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: MSizes.sm),
                  if (filtered.isEmpty)
                    const MEmptyState(
                      compact: true,
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions for this account yet',
                    )
                  else
                    ...filtered.map(
                      (tx) {
                        final isTransfer = tx.type == TransactionType.transfer;
                        return Dismissible(
                          key: ValueKey(tx.tId),
                          direction: DismissDirection.horizontal,
                          background: Container(
                            alignment: Alignment.centerLeft,
                            margin: const EdgeInsets.only(bottom: 12.0),
                            padding: const EdgeInsets.only(left: MSizes.lg),
                            decoration: BoxDecoration(
                              color: MColors.primary.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                            ),
                          ),
                          secondaryBackground: Container(
                            alignment: Alignment.centerRight,
                            margin: const EdgeInsets.only(bottom: 12.0),
                            padding: const EdgeInsets.only(right: MSizes.lg),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            if (direction == DismissDirection.startToEnd) {
                              MHelperFunctions.navigateToScreen(
                                context,
                                EditTransactionScreen(transaction: tx),
                              );
                              return false;
                            }
                            final confirmed = await MConfirmDialog.show(
                              context: context,
                              title: 'Delete transaction?',
                              message: 'This action cannot be undone.',
                              confirmLabel: 'Delete',
                              isDestructive: true,
                            );
                            if (!confirmed || !context.mounted) return false;
                            context
                                .read<TransactionBloc>()
                                .add(DeleteTransaction(tx));
                            return true;
                          },
                          child: MTransactionTile(
                            icon: isTransfer
                                ? Icons.swap_horiz_rounded
                                : getCategoryIcon(tx.category.iconIndex),
                            iconBgColor: isTransfer
                                ? MColors.primary
                                : Color(tx.category.color),
                            title: isTransfer ? 'Transfer' : tx.category.title,
                            note: tx.note,
                            amount: tx.amount,
                            type: tx.type,
                            time:
                                MHelperFunctions.formatDateHeader(tx.dateTime),
                            onTap: () {
                              showTransactionDetailSheet(context, tx);
                            },
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _AccountMonthlyStatementCard extends StatelessWidget {
  const _AccountMonthlyStatementCard({
    required this.account,
    required this.transactions,
    required this.month,
    required this.defaultAccountId,
    required this.canGoNext,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onPickMonth,
  });

  final AccountModel account;
  final List<TransactionModel> transactions;
  final DateTime month;
  final String? defaultAccountId;
  final bool canGoNext;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onPickMonth;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final statement = AccountRepository.computeMonthlyStatement(
      account: account,
      transactions: transactions,
      month: month,
      defaultAccountId: defaultAccountId,
    );

    final cardBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final dividerColor = isDark ? MColors.darkDivider : MColors.lightDivider;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return Container(
      padding: const EdgeInsets.all(MSizes.md),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly Statement',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                onPressed: onPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Previous month',
              ),
              InkWell(
                onTap: onPickMonth,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MSizes.sm,
                    vertical: 4,
                  ),
                  child: Text(
                    DateFormat('MMM yyyy').format(month),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: MColors.primary,
                        ),
                  ),
                ),
              ),
              IconButton(
                onPressed: canGoNext ? onNextMonth : null,
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Next month',
              ),
            ],
          ),
          const SizedBox(height: MSizes.sm),
          Divider(height: 1, thickness: 0.8, color: dividerColor),
          const SizedBox(height: MSizes.sm + 2),
          Row(
            children: [
              Expanded(
                child: _StatementMetric(
                  label: 'Opening',
                  value: MoneyFormat.amount(
                    statement.openingBalance,
                    symbol,
                    withSpace: true,
                  ),
                  labelColor: inkSecondary,
                ),
              ),
              Expanded(
                child: _StatementMetric(
                  label: 'Inflow',
                  value: '+${MoneyFormat.amount(statement.inflow, symbol)}',
                  valueColor: MColors.incomeGreen,
                  labelColor: inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: MSizes.sm + 2),
          Row(
            children: [
              Expanded(
                child: _StatementMetric(
                  label: 'Outflow',
                  value: '-${MoneyFormat.amount(statement.outflow, symbol)}',
                  valueColor: MColors.expenseRed,
                  labelColor: inkSecondary,
                ),
              ),
              Expanded(
                child: _StatementMetric(
                  label: 'Closing',
                  value: MoneyFormat.amount(
                    statement.closingBalance,
                    symbol,
                    withSpace: true,
                  ),
                  isBold: true,
                  labelColor: inkSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatementMetric extends StatelessWidget {
  const _StatementMetric({
    required this.label,
    required this.value,
    required this.labelColor,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: labelColor,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MoneyFormat.tabularStyle(
            Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                  color: valueColor,
                ),
          ),
        ),
      ],
    );
  }
}
