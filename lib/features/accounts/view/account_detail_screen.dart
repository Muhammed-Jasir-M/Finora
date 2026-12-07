import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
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
import 'package:finora/shared/widgets/transaction_tile.dart';

class AccountDetailScreen extends StatelessWidget {
  const AccountDetailScreen({super.key, required this.accountId});

  final String accountId;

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
      context.read<AccountBloc>().add(DeleteAccount(accountId));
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
            .where((a) => a.id == accountId)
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
