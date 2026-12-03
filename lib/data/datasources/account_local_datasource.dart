import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/data/models/account/account_model.dart';

class AccountLocalDatasource {
  AccountLocalDatasource({required Box<AccountModel> box}) : _box = box;

  final Box<AccountModel> _box;

  List<AccountModel> getAll() {
    return _box.values.map((item) => item.copyWith()).toList();
  }

  AccountModel? getById(String id) {
    final item = _box.get(id);
    return item?.copyWith();
  }

  Future<void> add(AccountModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> update(AccountModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
