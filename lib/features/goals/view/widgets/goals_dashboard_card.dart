import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/goals/view/add_goal_screen.dart';
import 'package:finora/features/goals/view/goal_detail_screen.dart';
import 'package:finora/features/goals/view/manage_goals_screen.dart';
import 'package:finora/features/goals/view/widgets/add_contribution_sheet.dart';
import 'package:finora/features/goals/view/widgets/goal_card.dart';

class GoalsDashboardCard extends StatelessWidget {
  const GoalsDashboardCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return BlocBuilder<GoalBloc, GoalState>(
      builder: (context, state) {
        if (state is! GoalLoaded) {
          return const SizedBox.shrink();
        }

        final active = state.activeGoals;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Savings Goals',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    MHelperFunctions.navigateToScreen(
                      context,
                      const ManageGoalsScreen(),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    active.isEmpty ? 'Open Goals' : 'View All',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: MColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: MSizes.sm),
            if (active.isEmpty)
              Material(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
                child: InkWell(
                  onTap: () {
                    MHelperFunctions.navigateToScreen(
                      context,
                      const AddGoalScreen(),
                    );
                  },
                  borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
                  child: Container(
                    padding: const EdgeInsets.all(MSizes.md),
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(MSizes.borderRadiusXl),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: MColors.primary.withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(MSizes.borderRadiusLg),
                          ),
                          child: const Icon(
                            Icons.flag_rounded,
                            color: MColors.primary,
                          ),
                        ),
                        const SizedBox(width: MSizes.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Start a Savings Goal',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Track your Emergency Fund, Vacation, or next purchase',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: inkSecondary),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...active.take(2).map(
                    (goal) => Padding(
                      padding: const EdgeInsets.only(bottom: MSizes.sm),
                      child: GoalCard(
                        goal: goal,
                        compact: true,
                        onTap: () {
                          MHelperFunctions.navigateToScreen(
                            context,
                            GoalDetailScreen(goalId: goal.id),
                          );
                        },
                        onDeposit: () =>
                            AddContributionSheet.show(context, goal),
                      ),
                    ),
                  ),
          ],
        );
      },
    );
  }
}
