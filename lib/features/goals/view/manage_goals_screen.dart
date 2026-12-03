import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/goals/view/add_goal_screen.dart';
import 'package:finora/features/goals/view/goal_detail_screen.dart';
import 'package:finora/features/goals/view/widgets/add_contribution_sheet.dart';
import 'package:finora/features/goals/view/widgets/goal_card.dart';
import 'package:finora/features/goals/view/widgets/milestone_celebration_dialog.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';

class ManageGoalsScreen extends StatefulWidget {
  const ManageGoalsScreen({super.key});

  @override
  State<ManageGoalsScreen> createState() => _ManageGoalsScreenState();
}

class _ManageGoalsScreenState extends State<ManageGoalsScreen> {
  bool _showCompleted = false;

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
          'Savings Goals',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'finoraGoalsFab',
        onPressed: () {
          MHelperFunctions.navigateToScreen(
            context,
            const AddGoalScreen(),
          );
        },
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text(
          'New Goal',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: BlocConsumer<GoalBloc, GoalState>(
        listener: (context, state) {
          if (state is GoalError) {
            MHelperFunctions.showErrorSnackBar(
              context,
              title: 'Goal Error',
              message: state.message,
            );
          } else if (state is GoalSuccess) {
            if (state.milestoneReached != null && state.updatedGoal != null) {
              MilestoneCelebrationDialog.show(
                context,
                goalTitle: state.updatedGoal!.title,
                milestone: state.milestoneReached!,
              );
            } else {
              MHelperFunctions.showSuccessSnackBar(
                context,
                title: 'Savings Goals',
                message: state.message,
              );
            }
          }
        },
        builder: (context, state) {
          if (state is GoalLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is! GoalLoaded) {
            return const SizedBox.shrink();
          }

          if (state.goals.isEmpty) {
            return MEmptyState(
              icon: Icons.flag_rounded,
              title: 'No savings goals yet',
              subtitle:
                  'Create a sinking fund or savings target and track every deposit.',
              actionLabel: 'Create Goal',
              onAction: () {
                MHelperFunctions.navigateToScreen(
                  context,
                  const AddGoalScreen(),
                );
              },
            );
          }

          final displayed =
              _showCompleted ? state.completedGoals : state.activeGoals;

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
                          'TOTAL SAVED',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: inkSecondary,
                                    letterSpacing: 1.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: MSizes.xs),
                        Text(
                          MoneyFormat.amount(state.totalSaved, symbol),
                          style: MoneyFormat.tabularStyle(
                            Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: MColors.incomeGreen,
                                ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Target ${MoneyFormat.amount(state.totalTarget, symbol)}',
                      style: MoneyFormat.tabularStyle(
                        Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: inkSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              Row(
                children: [
                  ChoiceChip(
                    label: Text(
                      state.activeGoals.isEmpty
                          ? 'Active'
                          : 'Active (${state.activeGoals.length})',
                    ),
                    selected: !_showCompleted,
                    onSelected: (_) => setState(() => _showCompleted = false),
                  ),
                  const SizedBox(width: MSizes.sm),
                  ChoiceChip(
                    label: Text(
                      state.completedGoals.isEmpty
                          ? 'Completed'
                          : 'Completed (${state.completedGoals.length})',
                    ),
                    selected: _showCompleted,
                    onSelected: (_) => setState(() => _showCompleted = true),
                  ),
                ],
              ),
              const SizedBox(height: MSizes.md),
              if (displayed.isEmpty)
                MEmptyState(
                  compact: true,
                  icon: _showCompleted
                      ? Icons.emoji_events_outlined
                      : Icons.flag_outlined,
                  title: _showCompleted
                      ? 'No completed goals yet'
                      : 'All goals completed!',
                )
              else
                ...displayed.map(
                  (goal) => Padding(
                    padding: const EdgeInsets.only(bottom: MSizes.sm),
                    child: GoalCard(
                      goal: goal,
                      onTap: () {
                        MHelperFunctions.navigateToScreen(
                          context,
                          GoalDetailScreen(goalId: goal.id),
                        );
                      },
                      onDeposit: () => AddContributionSheet.show(context, goal),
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
