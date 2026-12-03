import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/account_detail_screen.dart';
import 'package:finora/features/accounts/view/add_account_screen.dart';
import 'package:finora/features/accounts/view/widgets/account_card.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';

class ManageAccountsScreen extends StatelessWidget {
  const ManageAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbol = CurrencyScope.of(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          'Accounts & Wallets',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'finoraAccountsFab',
        onPressed: () {
          MHelperFunctions.navigateToScreen(
            context,
            const AddAccountScreen(),
          );
        },
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text(
          'Add Account',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: BlocConsumer<AccountBloc, AccountState>(
        listener: (context, state) {
          if (state is AccountError) {
            MHelperFunctions.showErrorSnackBar(
              context,
              title: 'Account Error',
              message: state.message,
            );
          } else if (state is AccountSuccess) {
            MHelperFunctions.showSuccessSnackBar(
              context,
              title: 'Accounts Updated',
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          if (state is AccountLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is! AccountLoaded) {
            return const SizedBox.shrink();
          }
          if (state.accounts.isEmpty) {
            return MEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No accounts yet',
              subtitle:
                  'Add your Cash, Bank, UPI, or Credit Card accounts to track balances separately.',
              actionLabel: 'Add Account',
              onAction: () {
                MHelperFunctions.navigateToScreen(
                  context,
                  const AddAccountScreen(),
                );
              },
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              MSizes.md,
              MSizes.sm,
              MSizes.md,
              100,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(MSizes.md),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL NET BALANCE',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: inkSecondary,
                                    letterSpacing: 1.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: MSizes.xs),
                        Text(
                          state.totalBalance < 0
                              ? '-${MoneyFormat.amount(state.totalBalance.abs(), symbol)}'
                              : MoneyFormat.amount(state.totalBalance, symbol),
                          style: MoneyFormat.tabularStyle(
                            Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: state.totalBalance < 0
                                      ? MColors.expenseRed
                                      : null,
                                ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: MColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${state.accounts.length} ${state.accounts.length == 1 ? 'account' : 'accounts'}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: MColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              ...state.accounts.map(
                (account) => Padding(
                  padding: const EdgeInsets.only(bottom: MSizes.sm),
                  child: AccountCard(
                    account: account,
                    balance: state.balanceFor(account.id),
                    onTap: () {
                      MHelperFunctions.navigateToScreen(
                        context,
                        AccountDetailScreen(accountId: account.id),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
