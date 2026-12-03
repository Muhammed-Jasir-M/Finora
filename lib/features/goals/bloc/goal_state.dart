part of 'goal_bloc.dart';

abstract class GoalState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GoalInitial extends GoalState {}

class GoalLoading extends GoalState {}

class GoalLoaded extends GoalState {
  GoalLoaded({required this.goals});

  final List<SavingsGoalModel> goals;

  List<SavingsGoalModel> get activeGoals =>
      goals.where((g) => !g.isCompleted && g.savedAmount < g.targetAmount).toList();

  List<SavingsGoalModel> get completedGoals =>
      goals.where((g) => g.isCompleted || g.savedAmount >= g.targetAmount).toList();

  double get totalSaved =>
      goals.fold<double>(0.0, (sum, g) => sum + g.savedAmount);

  double get totalTarget =>
      goals.fold<double>(0.0, (sum, g) => sum + g.targetAmount);

  @override
  List<Object?> get props => [goals];
}

class GoalSuccess extends GoalLoaded {
  GoalSuccess({
    required super.goals,
    required this.message,
    this.updatedGoal,
    this.milestoneReached,
  });

  final String message;
  final SavingsGoalModel? updatedGoal;
  final int? milestoneReached;

  @override
  List<Object?> get props => [goals, message, updatedGoal, milestoneReached];
}

class GoalError extends GoalState {
  GoalError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
