import 'package:finora/data/datasources/debt_local_datasource.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';

class DebtSummary {
  final double totalLentRemaining;
  final double totalBorrowedRemaining;
  final int activeLentCount;
  final int activeBorrowedCount;
  final int settledCount;

  const DebtSummary({
    required this.totalLentRemaining,
    required this.totalBorrowedRemaining,
    required this.activeLentCount,
    required this.activeBorrowedCount,
    required this.settledCount,
  });

  double get netBalance => totalLentRemaining - totalBorrowedRemaining;
}

class DebtRepository {
  DebtRepository({required DebtLocalDatasource datasource})
      : _datasource = datasource;

  final DebtLocalDatasource _datasource;

  List<DebtModel> getAll() => _datasource.getAll();

  DebtModel? getById(String id) => _datasource.getById(id);

  Future<void> add(DebtModel model) async {
    await _datasource.add(model);
  }

  Future<void> update(DebtModel model) async {
    await _datasource.update(model);
  }

  Future<void> delete(String id) async {
    await _datasource.delete(id);
  }

  Future<void> addSettlement(
      String debtId, DebtSettlementModel settlement) async {
    final debt = _datasource.getById(debtId);
    if (debt == null) return;

    final updatedSettlements = List<DebtSettlementModel>.from(debt.settlements)
      ..add(settlement);
    final totalPaid =
        updatedSettlements.fold<double>(0.0, (sum, s) => sum + s.amount);
    final isSettled = totalPaid >= debt.totalAmount;

    final updated = debt.copyWith(
      settlements: updatedSettlements,
      isSettled: isSettled,
    );
    await _datasource.update(updated);
  }

  Future<void> deleteSettlement(String debtId, String settlementId) async {
    final debt = _datasource.getById(debtId);
    if (debt == null) return;

    final updatedSettlements =
        debt.settlements.where((s) => s.id != settlementId).toList();
    final totalPaid =
        updatedSettlements.fold<double>(0.0, (sum, s) => sum + s.amount);
    final isSettled = totalPaid >= debt.totalAmount;

    final updated = debt.copyWith(
      settlements: updatedSettlements,
      isSettled: isSettled,
    );
    await _datasource.update(updated);
  }

  DebtSummary getSummary() {
    final all = _datasource.getAll();
    double totalLent = 0;
    double totalBorrowed = 0;
    int activeLent = 0;
    int activeBorrowed = 0;
    int settled = 0;

    for (final debt in all) {
      if (debt.isSettled || debt.remainingAmount <= 0) {
        settled++;
      } else if (debt.type == DebtType.lent) {
        totalLent += debt.remainingAmount;
        activeLent++;
      } else {
        totalBorrowed += debt.remainingAmount;
        activeBorrowed++;
      }
    }

    return DebtSummary(
      totalLentRemaining: totalLent,
      totalBorrowedRemaining: totalBorrowed,
      activeLentCount: activeLent,
      activeBorrowedCount: activeBorrowed,
      settledCount: settled,
    );
  }

  Future<void> clearAll() async {
    await _datasource.clearAll();
  }
}
