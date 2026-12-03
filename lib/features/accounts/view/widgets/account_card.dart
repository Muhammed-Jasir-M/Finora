import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';
import 'package:finora/core/currency/currency_scope.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbol = CurrencyScope.of(context);
    final accent = Color(account.color);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;
    final inkPrimary =
        isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    final isCredit = account.type == AccountType.creditCard;
    final hasLimit = isCredit && (account.creditLimit ?? 0) > 0;
    final usedAmount = balance < 0 ? balance.abs() : 0.0;
    final utilization = hasLimit
        ? (usedAmount / account.creditLimit!).clamp(0.0, 1.0)
        : 0.0;

    return Material(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
        child: Container(
          width: compact ? 168 : double.infinity,
          padding: EdgeInsets.all(compact ? 14 : MSizes.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
            border: Border.all(
              color: account.isDefault
                  ? MColors.primary.withValues(alpha: 0.45)
                  : borderColor,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 34 : 40,
                    height: compact ? 34 : 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius:
                          BorderRadius.circular(MSizes.borderRadiusLg),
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
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: inkPrimary,
                                  ),
                        ),
                        Text(
                          account.type.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: inkSecondary,
                                    fontSize: 11,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  if (account.isDefault && !compact)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: MColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Default',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: MColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: compact ? 12 : MSizes.md),
              Text(
                balance < 0
                    ? '-${MoneyFormat.amount(balance.abs(), symbol)}'
                    : MoneyFormat.amount(balance, symbol),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: MoneyFormat.tabularStyle(
                  (compact
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.titleLarge)
                      ?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: balance < 0 ? MColors.expenseRed : inkPrimary,
                  ),
                ),
              ),
              if (hasLimit) ...[
                const SizedBox(height: MSizes.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: utilization,
                    minHeight: 4,
                    backgroundColor:
                        isDark ? MColors.darkDivider : MColors.lightDivider,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      utilization > 0.8 ? MColors.expenseRed : accent,
                    ),
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Limit ${MoneyFormat.amount(account.creditLimit!, symbol)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: inkSecondary,
                          fontSize: 11,
                        ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
