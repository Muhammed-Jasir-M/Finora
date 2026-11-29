import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/data/models/debt/debt_model.dart';

class DebtLocalDatasource {
  DebtLocalDatasource({required Box<DebtModel> box}) : _box = box;

  final Box<DebtModel> _box;

  List<DebtModel> getAll() {
    return _box.values.map((item) => item.copyWith()).toList();
  }

  DebtModel? getById(String id) {
    final item = _box.get(id);
    return item?.copyWith();
  }

  Future<void> add(DebtModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> update(DebtModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
