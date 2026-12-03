import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
    this.onDeposit,
    this.compact = false,
  });

  final SavingsGoalModel goal;
  final VoidCallback? onTap;
  final VoidCallback? onDeposit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final accent = Color(goal.color);
    final borderColor = isDark
        ? MColors.outline.withValues(alpha: 0.18)
        : MColors.outline.withValues(alpha: 0.35);
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;
    final inkPrimary =
        isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    final percent = (goal.progress * 100).round();
    final isComplete =
        goal.isCompleted || goal.savedAmount >= goal.targetAmount;

    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : MSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 36 : 42,
                    height: compact ? 36 : 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      AccountGoalIcons.goalIcon(goal.iconIndex),
                      color: accent,
                      size: compact ? 18 : 22,
                    ),
                  ),
                  const SizedBox(width: MSizes.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: inkPrimary,
                                  ),
                        ),
                        if (goal.targetDate != null && !compact)
                          Text(
                            'Target ${DateFormat.yMMMd().format(goal.targetDate!)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: inkSecondary,
                                      fontSize: 11.5,
                                    ),
                          ),
                      ],
                    ),
                  ),
                  if (onDeposit != null && !isComplete)
                    Material(
                      color: MColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onDeposit,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add,
                                size: 15,
                                color: MColors.primary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Deposit',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: MColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      '$percent%',
                      style: MoneyFormat.tabularStyle(
                        Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isComplete ? MColors.incomeGreen : accent,
                            ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: compact ? MSizes.sm : MSizes.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: goal.progress,
                  minHeight: compact ? 6 : 8,
                  backgroundColor:
                      isDark ? MColors.darkDivider : MColors.lightDivider,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isComplete ? MColors.incomeGreen : accent,
                  ),
                ),
              ),
              const SizedBox(height: MSizes.xs + 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${MoneyFormat.amount(goal.savedAmount, symbol)} saved',
                    style: MoneyFormat.tabularStyle(
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: inkPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  Text(
                    'of ${MoneyFormat.amount(goal.targetAmount, symbol)}',
                    style: MoneyFormat.tabularStyle(
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: inkSecondary,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
