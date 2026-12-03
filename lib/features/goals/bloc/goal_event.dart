part of 'goal_bloc.dart';

abstract class GoalEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadGoals extends GoalEvent {}

class AddGoal extends GoalEvent {
  AddGoal(this.goal);

  final SavingsGoalModel goal;

  @override
  List<Object?> get props => [goal];
}

class UpdateGoal extends GoalEvent {
  UpdateGoal(this.goal);

  final SavingsGoalModel goal;

  @override
  List<Object?> get props => [goal];
}

class DeleteGoal extends GoalEvent {
  DeleteGoal(this.goalId);

  final String goalId;

  @override
  List<Object?> get props => [goalId];
}

class AddContribution extends GoalEvent {
  AddContribution({
    required this.goalId,
    required this.contribution,
  });

  final String goalId;
  final GoalContributionModel contribution;

  @override
  List<Object?> get props => [goalId, contribution];
}

class UpdateContribution extends GoalEvent {
  UpdateContribution({
    required this.goalId,
    required this.contribution,
  });

  final String goalId;
  final GoalContributionModel contribution;

  @override
  List<Object?> get props => [goalId, contribution];
}

class DeleteContribution extends GoalEvent {
  DeleteContribution({
    required this.goalId,
    required this.contributionId,
  });

  final String goalId;
  final String contributionId;

  @override
  List<Object?> get props => [goalId, contributionId];
}
