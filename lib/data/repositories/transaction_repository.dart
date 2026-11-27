import 'package:finora/data/datasources/transaction_local_datasource.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';

class TransactionRepository {
  TransactionRepository({
    required TransactionLocalDatasource datasource,
  }) : _datasource = datasource;

  final TransactionLocalDatasource _datasource;

  Future<List<TransactionModel>> getAll() async {
    return _datasource.getAll();
  }

  Future<void> add(TransactionModel transaction) async {
    await _datasource.add(transaction);
  }

  Future<void> update(TransactionModel transaction) async {
    await _datasource.update(transaction);
  }

  Future<void> delete(TransactionModel transaction) async {
    await _datasource.delete(transaction);
  }

  Future<void> clearAll() async {
    await _datasource.clearAll();
  }

  Future<void> syncCategory(CategoryModel category) async {
    await _datasource.syncCategory(category);
  }

  bool hasTransactionsForCategory(String categoryId) {
    return _datasource.hasTransactionsForCategory(categoryId);
  }
}
