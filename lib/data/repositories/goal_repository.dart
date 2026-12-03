import 'package:finora/data/datasources/goal_local_datasource.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';

class GoalRepository {
  GoalRepository({required GoalLocalDatasource datasource})
      : _datasource = datasource;

  final GoalLocalDatasource _datasource;

  List<SavingsGoalModel> getAll() => _datasource.getAll();

  SavingsGoalModel? getById(String id) => _datasource.getById(id);

  Future<void> add(SavingsGoalModel model) async {
    await _datasource.add(model);
  }

  Future<void> update(SavingsGoalModel model) async {
    await _datasource.update(model);
  }

  Future<void> delete(String id) async {
    await _datasource.delete(id);
  }

  Future<void> clearAll() async {
    await _datasource.clearAll();
  }

  /// Adds a contribution and returns the newly crossed milestone (25, 50, 75, or 100),
  /// or `null` if no new milestone threshold was crossed.
  Future<int?> addContribution(
    String goalId,
    GoalContributionModel contribution,
  ) async {
    final goal = _datasource.getById(goalId);
    if (goal == null) return null;

    final previousMilestone = goal.milestoneReached;
    final updatedContributions =
        List<GoalContributionModel>.from(goal.contributions)..add(contribution);
    final totalSaved = updatedContributions.fold<double>(
      0.0,
      (sum, item) => sum + item.amount,
    );

    final updated = goal.copyWith(
      contributions: updatedContributions,
      isCompleted: totalSaved >= goal.targetAmount,
    );
    await _datasource.update(updated);

    final newMilestone = updated.milestoneReached;
    return newMilestone > previousMilestone ? newMilestone : null;
  }

  Future<int?> updateContribution(
    String goalId,
    GoalContributionModel updatedContribution,
  ) async {
    final goal = _datasource.getById(goalId);
    if (goal == null) return null;

    final previousMilestone = goal.milestoneReached;
    final updatedContributions = goal.contributions
        .map((c) => c.id == updatedContribution.id ? updatedContribution : c)
        .toList();
    final totalSaved = updatedContributions.fold<double>(
      0.0,
      (sum, item) => sum + item.amount,
    );

    final updated = goal.copyWith(
      contributions: updatedContributions,
      isCompleted: totalSaved >= goal.targetAmount,
    );
    await _datasource.update(updated);

    final newMilestone = updated.milestoneReached;
    return newMilestone > previousMilestone ? newMilestone : null;
  }

  Future<void> deleteContribution(
    String goalId,
    String contributionId,
  ) async {
    final goal = _datasource.getById(goalId);
    if (goal == null) return;

    final updatedContributions =
        goal.contributions.where((c) => c.id != contributionId).toList();
    final totalSaved = updatedContributions.fold<double>(
      0.0,
      (sum, item) => sum + item.amount,
    );

    final updated = goal.copyWith(
      contributions: updatedContributions,
      isCompleted: totalSaved >= goal.targetAmount,
    );
    await _datasource.update(updated);
  }
}
