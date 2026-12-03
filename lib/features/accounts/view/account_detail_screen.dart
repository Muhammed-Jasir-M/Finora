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
import 'package:finora/features/transactions/view/transaction_detail_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/transaction_tile.dart';

class AccountDetailScreen extends StatelessWidget {
  const AccountDetailScreen({super.key, required this.accountId});

  final String accountId;

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: Text(
          'Delete "$name"? Existing transactions will remain and fall back to your default account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: MColors.expenseRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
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
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          context
                              .read<AccountBloc>()
                              .add(SetDefaultAccount(account.id));
                        },
                        icon: const Icon(Icons.star_outline_rounded),
                        label: const Text('Set as Default Account'),
                      ),
                    ),
                  ],
                  const SizedBox(height: MSizes.lg),
                  Text(
                    'Transactions (${filtered.length})',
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
                        return MTransactionTile(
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
                          time: MHelperFunctions.formatDateHeader(tx.dateTime),
                          onTap: () {
                            MHelperFunctions.navigateToScreen(
                              context,
                              TransactionDetailScreen(transaction: tx),
                            );
                          },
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
