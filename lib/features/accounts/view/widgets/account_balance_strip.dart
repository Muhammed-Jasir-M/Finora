import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/account_detail_screen.dart';
import 'package:finora/features/accounts/view/manage_accounts_screen.dart';

class AccountBalanceStrip extends StatelessWidget {
  const AccountBalanceStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        if (state is! AccountLoaded || state.accounts.isEmpty) {
          return const SizedBox.shrink();
        }

        final totalBalance = state.totalBalance;
        final totalFormatted = totalBalance < 0
            ? '-${MoneyFormat.amount(totalBalance.abs(), symbol)}'
            : MoneyFormat.amount(totalBalance, symbol);

        return Material(
          color: isDark ? MColors.cardDark : MColors.cardLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
            side: BorderSide(
              color: isDark
                  ? MColors.outline.withValues(alpha: 0.20)
                  : MColors.outline.withValues(alpha: 0.35),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              MHelperFunctions.navigateToScreen(
                context,
                const ManageAccountsScreen(),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(MSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: MColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_rounded,
                              size: 18,
                              color: MColors.primary,
                            ),
                          ),
                          const SizedBox(width: MSizes.sm),
                          Text(
                            'Accounts & Wallets',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            'View all',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: MColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: MColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: MSizes.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Net Balance',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: inkSecondary,
                            ),
                      ),
                      Text(
                        totalFormatted,
                        style: MoneyFormat.tabularStyle(
                          Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: totalBalance < 0
                                    ? MColors.expenseRed
                                    : null,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MSizes.sm + 2),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = MSizes.sm;
                      final itemWidth = (constraints.maxWidth - spacing) / 2;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: state.accounts.map((account) {
                          final balance = state.balanceFor(account.id);
                          return SizedBox(
                            width: itemWidth,
                            child: _CompactAccountTile(
                              account: account,
                              balance: balance,
                              symbol: symbol,
                              isDark: isDark,
                              onTap: () {
                                MHelperFunctions.navigateToScreen(
                                  context,
                                  AccountDetailScreen(accountId: account.id),
                                );
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CompactAccountTile extends StatelessWidget {
  const _CompactAccountTile({
    required this.account,
    required this.balance,
    required this.symbol,
    required this.isDark,
    required this.onTap,
  });

  final AccountModel account;
  final double balance;
  final String symbol;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(account.color);
    final formatted = balance < 0
        ? '-${MoneyFormat.amount(balance.abs(), symbol)}'
        : MoneyFormat.amount(balance, symbol);

    return Material(
      color: isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
        side: BorderSide(
          color: isDark ? MColors.darkBorder : MColors.lightDivider,
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  AccountGoalIcons.accountIcon(
                    account.iconIndex,
                    account.type,
                  ),
                  size: 16,
                  color: accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      account.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      formatted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MoneyFormat.tabularStyle(
                        Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: balance < 0 ? MColors.expenseRed : null,
                            ),
                      ),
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
}
