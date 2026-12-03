import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/goals/view/add_goal_screen.dart';
import 'package:finora/features/goals/view/widgets/add_contribution_sheet.dart';
import 'package:finora/features/goals/view/widgets/goal_card.dart';
import 'package:finora/features/goals/view/widgets/milestone_celebration_dialog.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/empty_state.dart';

class GoalDetailScreen extends StatelessWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _confirmDeleteGoal(BuildContext context, String title) async {
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Delete Goal?',
      message: 'Delete "$title" and all its deposit history?',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && context.mounted) {
      context.read<GoalBloc>().add(DeleteGoal(goalId));
      Navigator.of(context).pop();
    }
  }

  Future<bool> _confirmDeleteDeposit(
    BuildContext context, {
    required String contributionId,
    required String formattedAmount,
  }) async {
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Remove Deposit?',
      message: 'Remove the $formattedAmount deposit from this goal?',
      confirmLabel: 'Remove',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && context.mounted) {
      context.read<GoalBloc>().add(
            DeleteContribution(
              goalId: goalId,
              contributionId: contributionId,
            ),
          );
      return true;
    }
    return false;
  }

  Future<void> _showDepositDetailSheet(
    BuildContext context, {
    required SavingsGoalModel goal,
    required GoalContributionModel contribution,
    required String formattedAmount,
  }) async {
    final isDark = MHelperFunctions.isDarkMode(context);
    final sheetBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    String? accountName;
    final accState = context.read<AccountBloc>().state;
    if (accState is AccountLoaded && contribution.accountId != null) {
      accountName = accState.accounts
          .where((a) => a.id == contribution.accountId)
          .firstOrNull
          ?.name;
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return SafeArea(
          child: Material(
            color: sheetBg,
            shape: RoundedRectangleBorder(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              side: BorderSide(color: borderColor, width: 0.8),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                MSizes.defaultSpace,
                MSizes.md,
                MSizes.defaultSpace,
                MSizes.defaultSpace,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: MSizes.md),
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: MColors.incomeGreen.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: MColors.incomeGreen,
                        ),
                      ),
                      const SizedBox(width: MSizes.sm + 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formattedAmount,
                              style: MoneyFormat.tabularStyle(
                                Theme.of(sheetCtx)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: MColors.incomeGreen,
                                    ),
                              ),
                            ),
                            Text(
                              DateFormat('EEEE, d MMM yyyy')
                                  .format(contribution.date),
                              style: Theme.of(sheetCtx)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: inkSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (accountName != null || contribution.note.isNotEmpty) ...[
                    const SizedBox(height: MSizes.md),
                    Divider(
                      height: 1,
                      color:
                          isDark ? MColors.darkDivider : MColors.lightDivider,
                    ),
                    const SizedBox(height: MSizes.sm + 4),
                    if (accountName != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 16,
                              color: inkSecondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'From $accountName',
                              style: Theme.of(sheetCtx).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    if (contribution.note.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.notes_rounded,
                            size: 16,
                            color: inkSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              contribution.note,
                              style: Theme.of(sheetCtx).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                  ],
                  const SizedBox(height: MSizes.lg),
                  Row(
                    children: [
                      Expanded(
                        child: MButton(
                          icon: Icons.edit_outlined,
                          btnTitle: 'Edit',
                          width: double.infinity,
                          onTap: () {
                            Navigator.pop(sheetCtx);
                            AddContributionSheet.show(
                              context,
                              goal,
                              existingContribution: contribution,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: MSizes.sm + 4),
                      Expanded(
                        child: MButton(
                          icon: Icons.delete_outline_rounded,
                          btnTitle: 'Delete',
                          btnColor: MColors.expenseRed.withValues(alpha: 0.14),
                          textColor: MColors.expenseRed,
                          iconColor: MColors.expenseRed,
                          width: double.infinity,
                          onTap: () async {
                            Navigator.pop(sheetCtx);
                            await _confirmDeleteDeposit(
                              context,
                              contributionId: contribution.id,
                              formattedAmount: formattedAmount,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final borderColor = isDark
        ? MColors.outline.withValues(alpha: 0.18)
        : MColors.outline.withValues(alpha: 0.35);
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
                onPressed: () => _confirmDeleteGoal(context, goal.title),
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
              MSizes.defaultSpace,
              MSizes.sm,
              MSizes.defaultSpace,
              100,
            ),
            children: [
              GoalCard(goal: goal),
              const SizedBox(height: MSizes.md),
              Container(
                padding: const EdgeInsets.all(MSizes.md),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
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
                              color:
                                  reached ? MColors.incomeGreen : borderColor,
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
                contributions.isEmpty
                    ? 'Deposit History'
                    : 'Deposit History (${contributions.length})',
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
                  subtitle:
                      'Tap Add Deposit to allocate savings toward this goal.',
                )
              else
                ...contributions.map(
                  (c) {
                    final formattedAmount =
                        MoneyFormat.signed(c.amount, symbol, isIncome: true);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: MSizes.xs + 2),
                      child: Dismissible(
                        key: ValueKey(c.id),
                        direction: DismissDirection.horizontal,
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: MSizes.lg),
                          decoration: BoxDecoration(
                            color: MColors.primary.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(
                              MSizes.borderRadiusLg,
                            ),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                        ),
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: MSizes.lg),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(
                              MSizes.borderRadiusLg,
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            await AddContributionSheet.show(
                              context,
                              goal,
                              existingContribution: c,
                            );
                            return false;
                          }
                          return _confirmDeleteDeposit(
                            context,
                            contributionId: c.id,
                            formattedAmount: formattedAmount,
                          );
                        },
                        child: Material(
                          color: surfaceColor,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(MSizes.borderRadiusLg),
                            side: BorderSide(color: borderColor),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            onTap: () => _showDepositDetailSheet(
                              context,
                              goal: goal,
                              contribution: c,
                              formattedAmount: formattedAmount,
                            ),
                            leading: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color:
                                    MColors.incomeGreen.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(
                                    MSizes.borderRadiusMd),
                              ),
                              child: const Icon(
                                Icons.arrow_upward_rounded,
                                color: MColors.incomeGreen,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              formattedAmount,
                              style: MoneyFormat.tabularStyle(
                                Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: MColors.incomeGreen,
                                    ),
                              ),
                            ),
                            subtitle: Text(
                              c.note.isNotEmpty
                                  ? '${c.note} • ${DateFormat.yMMMd().format(c.date)}'
                                  : DateFormat.yMMMd().format(c.date),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: inkSecondary),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
