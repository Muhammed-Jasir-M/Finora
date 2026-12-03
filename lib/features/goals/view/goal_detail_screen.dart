import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/goals/view/add_goal_screen.dart';
import 'package:finora/features/goals/view/widgets/add_contribution_sheet.dart';
import 'package:finora/features/goals/view/widgets/goal_card.dart';
import 'package:finora/features/goals/view/widgets/milestone_celebration_dialog.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';

class GoalDetailScreen extends StatelessWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _confirmDelete(BuildContext context, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Goal?'),
        content: Text('Delete "$title" and all its deposit history?'),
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
      context.read<GoalBloc>().add(DeleteGoal(goalId));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbol = CurrencyScope.of(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return BlocConsumer<GoalBloc, GoalState>(
      listener: (context, state) {
        if (state is GoalSuccess &&
            state.milestoneReached != null &&
            state.updatedGoal?.id == goalId) {
          MilestoneCelebrationDialog.show(
            context,
            goalTitle: state.updatedGoal!.title,
            milestone: state.milestoneReached!,
          );
        }
      },
      builder: (context, state) {
        if (state is! GoalLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final goal = state.goals.where((g) => g.id == goalId).firstOrNull;
        if (goal == null) {
          return Scaffold(
            appBar: MAppBar(showBackArrow: true, title: const Text('Goal')),
            body: const MEmptyState(
              icon: Icons.flag_outlined,
              title: 'Goal not found',
            ),
          );
        }

        final milestones = [25, 50, 75, 100];
        final currentMilestone = goal.milestoneReached;
        final contributions = List.of(goal.contributions)
          ..sort((a, b) => b.date.compareTo(a.date));

        return Scaffold(
          appBar: MAppBar(
            showBackArrow: true,
            title: Text(
              goal.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit Goal',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  MHelperFunctions.navigateToScreen(
                    context,
                    AddGoalScreen(existingGoal: goal),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete Goal',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, goal.title),
              ),
            ],
          ),
          floatingActionButton: goal.isCompleted
              ? null
              : FloatingActionButton.extended(
                  heroTag: 'finoraGoalDepositFab',
                  onPressed: () => AddContributionSheet.show(context, goal),
                  icon: const Icon(Icons.add, color: Colors.black),
                  label: const Text(
                    'Add Deposit',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              MSizes.md,
              MSizes.sm,
              MSizes.md,
              100,
            ),
            children: [
              GoalCard(goal: goal),
              const SizedBox(height: MSizes.md),
              Container(
                padding: const EdgeInsets.all(MSizes.md),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Milestones',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: MSizes.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: milestones.map((m) {
                        final reached = currentMilestone >= m;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: reached
                                ? MColors.incomeGreen.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: reached ? MColors.incomeGreen : borderColor,
                            ),
                          ),
                          child: Text(
                            '$m%',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: reached
                                      ? MColors.incomeGreen
                                      : inkSecondary,
                                ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (goal.remainingAmount > 0) ...[
                      const SizedBox(height: MSizes.sm),
                      Text(
                        '${MoneyFormat.amount(goal.remainingAmount, symbol)} left to reach your target',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: inkSecondary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: MSizes.lg),
              Text(
                'Deposit History (${contributions.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: MSizes.sm),
              if (contributions.isEmpty)
                const MEmptyState(
                  compact: true,
                  icon: Icons.savings_outlined,
                  title: 'No deposits yet',
                  subtitle: 'Tap Add Deposit to allocate savings toward this goal.',
                )
              else
                ...contributions.map(
                  (c) => Container(
                    margin: const EdgeInsets.only(bottom: MSizes.xs),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius:
                          BorderRadius.circular(MSizes.borderRadiusLg),
                      border: Border.all(color: borderColor),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: MColors.incomeGreen.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(MSizes.borderRadiusMd),
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: MColors.incomeGreen,
                          size: 18,
                        ),
                      ),
                      title: Text(
                        MoneyFormat.signed(c.amount, symbol, isIncome: true),
                        style: MoneyFormat.tabularStyle(
                          Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: MColors.incomeGreen,
                              ),
                        ),
                      ),
                      subtitle: Text(
                        c.note.isNotEmpty
                            ? '${c.note} • ${DateFormat.yMMMd().format(c.date)}'
                            : DateFormat.yMMMd().format(c.date),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: inkSecondary,
                            ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove Deposit',
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () {
                          context.read<GoalBloc>().add(
                                DeleteContribution(
                                  goalId: goal.id,
                                  contributionId: c.id,
                                ),
                              );
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
