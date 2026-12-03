import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/data/repositories/goal_repository.dart';

part 'goal_event.dart';
part 'goal_state.dart';

class GoalBloc extends Bloc<GoalEvent, GoalState> {
  GoalBloc({required GoalRepository repository})
      : _repository = repository,
        super(GoalInitial()) {
    on<LoadGoals>(_onLoadGoals);
    on<AddGoal>(_onAddGoal);
    on<UpdateGoal>(_onUpdateGoal);
    on<DeleteGoal>(_onDeleteGoal);
    on<AddContribution>(_onAddContribution);
    on<UpdateContribution>(_onUpdateContribution);
    on<DeleteContribution>(_onDeleteContribution);

    add(LoadGoals());
  }

  final GoalRepository _repository;

  GoalRepository get repository => _repository;

  List<SavingsGoalModel> _sortedGoals() {
    final goals = _repository.getAll();
    goals.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return goals;
  }

  Future<void> _onLoadGoals(
    LoadGoals event,
    Emitter<GoalState> emit,
  ) async {
    if (state is GoalInitial) {
      emit(GoalLoading());
    }
    try {
      emit(GoalLoaded(goals: _sortedGoals()));
    } catch (_) {
      emit(GoalError('Unable to load savings goals. Please try again.'));
    }
  }

  Future<void> _onAddGoal(
    AddGoal event,
    Emitter<GoalState> emit,
  ) async {
    try {
      await _repository.add(event.goal);
      emit(GoalSuccess(
        goals: _sortedGoals(),
        message: 'Goal "${event.goal.title}" created.',
        updatedGoal: event.goal,
      ));
    } catch (_) {
      emit(GoalError('Unable to create savings goal.'));
    }
  }

  Future<void> _onUpdateGoal(
    UpdateGoal event,
    Emitter<GoalState> emit,
  ) async {
    try {
      final isDone = event.goal.savedAmount >= event.goal.targetAmount;
      final updated = event.goal.copyWith(isCompleted: isDone);
      await _repository.update(updated);
      emit(GoalSuccess(
        goals: _sortedGoals(),
        message: 'Goal "${updated.title}" updated.',
        updatedGoal: updated,
      ));
    } catch (_) {
      emit(GoalError('Unable to update savings goal.'));
    }
  }

  Future<void> _onDeleteGoal(
    DeleteGoal event,
    Emitter<GoalState> emit,
  ) async {
    try {
      await _repository.delete(event.goalId);
      emit(GoalSuccess(
        goals: _sortedGoals(),
        message: 'Savings goal deleted.',
      ));
    } catch (_) {
      emit(GoalError('Unable to delete savings goal.'));
    }
  }

  Future<void> _onAddContribution(
    AddContribution event,
    Emitter<GoalState> emit,
  ) async {
    try {
      final milestone = await _repository.addContribution(
        event.goalId,
        event.contribution,
      );
      final updatedGoal = _repository.getById(event.goalId);
      emit(GoalSuccess(
        goals: _sortedGoals(),
        message: 'Deposit added to goal.',
        updatedGoal: updatedGoal,
        milestoneReached: milestone,
      ));
    } catch (_) {
      emit(GoalError('Unable to add deposit. Please try again.'));
    }
  }

  Future<void> _onUpdateContribution(
    UpdateContribution event,
    Emitter<GoalState> emit,
  ) async {
    try {
      final milestone = await _repository.updateContribution(
        event.goalId,
        event.contribution,
      );
      final updatedGoal = _repository.getById(event.goalId);
      emit(GoalSuccess(
        goals: _sortedGoals(),
        message: 'Deposit updated.',
        updatedGoal: updatedGoal,
        milestoneReached: milestone,
      ));
    } catch (_) {
      emit(GoalError('Unable to update deposit. Please try again.'));
    }
  }

  Future<void> _onDeleteContribution(
    DeleteContribution event,
    Emitter<GoalState> emit,
  ) async {
    try {
      await _repository.deleteContribution(
        event.goalId,
        event.contributionId,
      );
      final updatedGoal = _repository.getById(event.goalId);
      emit(GoalSuccess(
        goals: _sortedGoals(),
        message: 'Deposit removed.',
        updatedGoal: updatedGoal,
      ));
    } catch (_) {
      emit(GoalError('Unable to remove deposit.'));
    }
  }
}
