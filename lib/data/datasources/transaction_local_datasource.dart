import 'package:hive_flutter/hive_flutter.dart';
import 'package:money_tracker_app/data/models/category/category_model.dart';
import 'package:money_tracker_app/data/models/transaction/transaction_model.dart';

class TransactionLocalDatasource {
  TransactionLocalDatasource({required Box<TransactionModel> box}) : _box = box;

  final Box<TransactionModel> _box;

  List<TransactionModel> getAll() {
    return _box.values.toList();
  }

  Future<void> add(TransactionModel transaction) async {
    await _box.add(transaction);
  }

  dynamic _resolveKey(TransactionModel transaction) {
    if (transaction.key != null && _box.containsKey(transaction.key)) {
      return transaction.key;
    }
    for (final key in _box.keys) {
      final item = _box.get(key);
      if (item != null && item.tId == transaction.tId) {
        return key;
      }
    }
    return null;
  }

  Future<void> update(TransactionModel transaction) async {
    final key = _resolveKey(transaction);
    if (key != null) {
      await _box.put(key, transaction);
    }
  }

  Future<void> delete(TransactionModel transaction) async {
    final key = _resolveKey(transaction);
    if (key != null) {
      await _box.delete(key);
    }
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  Future<void> syncCategory(CategoryModel category) async {
    for (final transaction in _box.values) {
      if (transaction.category.cId == category.cId) {
        transaction.category.title = category.title;
        transaction.category.iconIndex = category.iconIndex;
        transaction.category.color = category.color;
        transaction.category.type = category.type;
        await _box.put(transaction.key, transaction);
      }
    }
  }

  bool hasTransactionsForCategory(String categoryId) {
    return _box.values.any((t) => t.category.cId == categoryId);
  }
}
