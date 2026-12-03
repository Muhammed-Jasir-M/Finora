import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/goals/view/add_goal_screen.dart';
import 'package:finora/features/goals/view/goal_detail_screen.dart';
import 'package:finora/features/goals/view/manage_goals_screen.dart';

class GoalsDashboardCard extends StatefulWidget {
  const GoalsDashboardCard({super.key});

  @override
  State<GoalsDashboardCard> createState() => _GoalsDashboardCardState();
}

class _GoalsDashboardCardState extends State<GoalsDashboardCard> {
  bool _isExpanded = false;
  static const int _collapsedLimit = 2;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return BlocBuilder<GoalBloc, GoalState>(
      builder: (context, state) {
        if (state is! GoalLoaded) {
          return const SizedBox.shrink();
        }

        final active = state.activeGoals;
        final hasMore = active.length > _collapsedLimit;
        final displayGoals = (hasMore && !_isExpanded)
            ? active.take(_collapsedLimit).toList()
            : active;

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
                active.isEmpty
                    ? const AddGoalScreen()
                    : const ManageGoalsScreen(),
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
                              color:
                                  MColors.incomeGreen.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.savings_outlined,
                              size: 18,
                              color: MColors.incomeGreen,
                            ),
                          ),
                          const SizedBox(width: MSizes.sm),
                          Text(
                            'Savings Goals',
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
                            active.isEmpty ? 'Create' : 'View all',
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
                  const SizedBox(height: MSizes.sm + 2),
                  if (active.isEmpty)
                    Text(
                      'Set aside funds for an Emergency Fund, New Phone, or Vacation.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: inkSecondary,
                          ),
                    )
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${active.length} active ${active.length == 1 ? 'goal' : 'goals'}',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: inkSecondary,
                                  ),
                        ),
                        Text(
                          '${MoneyFormat.amount(state.totalSaved, symbol)} / ${MoneyFormat.amount(state.totalTarget, symbol)}',
                          style: MoneyFormat.tabularStyle(
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: MColors.incomeGreen,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: MSizes.sm + 2),
                    ...displayGoals.map((goal) {
                      final accent = Color(goal.color);
                      final pct = (goal.progress * 100).round();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: MSizes.sm),
                        child: Material(
                          color: isDark
                              ? MColors.darkSurfaceSubtle
                              : MColors.lightSurfaceSubtle,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(MSizes.borderRadiusLg),
                            side: BorderSide(
                              color: isDark
                                  ? MColors.darkBorder
                                  : MColors.lightDivider,
                              width: 0.8,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              MHelperFunctions.navigateToScreen(
                                context,
                                GoalDetailScreen(goalId: goal.id),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        AccountGoalIcons.goalIcon(
                                            goal.iconIndex),
                                        size: 16,
                                        color: accent,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          goal.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        '$pct%',
                                        style: MoneyFormat.tabularStyle(
                                          Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: accent,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: goal.progress,
                                      minHeight: 5,
                                      backgroundColor: isDark
                                          ? MColors.darkDivider
                                          : MColors.lightDivider,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(accent),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (hasMore)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _isExpanded = !_isExpanded);
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isExpanded
                                    ? 'Show less'
                                    : 'Show ${active.length - _collapsedLimit} more',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: MColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: MColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
