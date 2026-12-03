import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.account,
    required this.balance,
    this.onTap,
    this.compact = false,
  });

  final AccountModel account;
  final double balance;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final accent = Color(account.color);
    final borderColor = account.isDefault
        ? MColors.primary.withValues(alpha: 0.45)
        : (isDark
            ? MColors.outline.withValues(alpha: 0.18)
            : MColors.outline.withValues(alpha: 0.35));
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;
    final inkPrimary =
        isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    final isCredit = account.type == AccountType.creditCard;
    final hasLimit = isCredit && (account.creditLimit ?? 0) > 0;
    final usedAmount = balance < 0 ? balance.abs() : 0.0;
    final utilization =
        hasLimit ? (usedAmount / account.creditLimit!).clamp(0.0, 1.0) : 0.0;
    final formattedBalance = balance < 0
        ? '-${MoneyFormat.amount(balance.abs(), symbol)}'
        : MoneyFormat.amount(balance, symbol);

    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: account.isDefault ? 1.2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : MSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 34 : 42,
                    height: compact ? 34 : 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      AccountGoalIcons.accountIcon(
                        account.iconIndex,
                        account.type,
                      ),
                      size: compact ? 18 : 20,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: MSizes.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                account.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: inkPrimary,
                                    ),
                              ),
                            ),
                            if (account.isDefault && !compact) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      MColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Default',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: MColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          account.type.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: inkSecondary,
                                    fontSize: 11.5,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: MSizes.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formattedBalance,
                          style: MoneyFormat.tabularStyle(
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: balance < 0
                                      ? MColors.expenseRed
                                      : inkPrimary,
                                ),
                          ),
                        ),
                        if (hasLimit)
                          Text(
                            'Limit ${MoneyFormat.amount(account.creditLimit!, symbol, decimals: 0)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: inkSecondary,
                                      fontSize: 11,
                                    ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
              if (compact) ...[
                const SizedBox(height: MSizes.sm + 2),
                Text(
                  formattedBalance,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MoneyFormat.tabularStyle(
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: balance < 0 ? MColors.expenseRed : inkPrimary,
                        ),
                  ),
                ),
              ],
              if (hasLimit) ...[
                const SizedBox(height: MSizes.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: utilization,
                    minHeight: 5,
                    backgroundColor:
                        isDark ? MColors.darkDivider : MColors.lightDivider,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      utilization > 0.8 ? MColors.expenseRed : accent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
