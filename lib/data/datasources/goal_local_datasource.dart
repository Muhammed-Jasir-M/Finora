import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';

class GoalLocalDatasource {
  GoalLocalDatasource({required Box<SavingsGoalModel> box}) : _box = box;

  final Box<SavingsGoalModel> _box;

  List<SavingsGoalModel> getAll() {
    return _box.values.map((item) => item.copyWith()).toList();
  }

  SavingsGoalModel? getById(String id) {
    final item = _box.get(id);
    return item?.copyWith();
  }

  Future<void> add(SavingsGoalModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> update(SavingsGoalModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
