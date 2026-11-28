import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';

class RecurringLocalDatasource {
  RecurringLocalDatasource({required Box<RecurringTransactionModel> box})
      : _box = box;

  final Box<RecurringTransactionModel> _box;

  List<RecurringTransactionModel> getAll() {
    return _box.values.map((item) => item.copyWith()).toList();
  }

  Future<void> add(RecurringTransactionModel model) async {
    await _box.put(model.rId, model);
  }

  Future<void> update(RecurringTransactionModel model) async {
    await _box.put(model.rId, model);
  }

  Future<void> delete(String rId) async {
    await _box.delete(rId);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
