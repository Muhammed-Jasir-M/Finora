import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/category_repository.dart';
import 'package:finora/data/repositories/debt_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';

part 'debt_event.dart';
part 'debt_state.dart';

class DebtBloc extends Bloc<DebtEvent, DebtState> {
  DebtBloc({
    required DebtRepository repository,
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
  })  : _repository = repository,
        _transactionRepository = transactionRepository,
        _categoryRepository = categoryRepository,
        super(DebtInitial()) {
    on<LoadDebts>(_onLoadDebts);
    on<AddDebt>(_onAddDebt);
    on<UpdateDebt>(_onUpdateDebt);
    on<DeleteDebt>(_onDeleteDebt);
    on<AddSettlement>(_onAddSettlement);
    on<DeleteSettlement>(_onDeleteSettlement);

    add(LoadDebts());
  }

  final DebtRepository _repository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;

  DebtRepository get repository => _repository;

  Future<CategoryModel> _resolveDefaultCategory(TransactionType type) async {
    final categories = await _categoryRepository.getAll();
    final matching = categories.where((c) => c.type == type).toList();
    if (matching.isNotEmpty) {
      final keywordMatches = matching.where(
        (c) {
          final title = c.title.toLowerCase();
          return title.contains('loan') ||
              title.contains('debt') ||
              title.contains('borrow') ||
              title.contains('lend') ||
              title.contains('friend');
        },
      ).toList();
      if (keywordMatches.isNotEmpty) {
        return keywordMatches.first;
      }
    }

    // Auto-create and persist a dedicated category so debts are never logged under Food, Salary, etc.
    final defaultTitle = type == TransactionType.expense
        ? 'Lending & Friends'
        : 'Borrowing & Friends';
    final newCategory = CategoryModel(
      cId: 'cat_debt_${type.name}',
      title: defaultTitle,
      iconIndex: 16, // Wallet icon
      color: type == TransactionType.expense ? 0xFFE53935 : 0xFF43A047,
      type: type,
    );
    await _categoryRepository.add(newCategory);
    return newCategory;
  }

  Future<void> _onLoadDebts(
    LoadDebts event,
    Emitter<DebtState> emit,
  ) async {
    emit(DebtLoading());
    try {
      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtLoaded(debts: debts, summary: summary));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onAddDebt(
    AddDebt event,
    Emitter<DebtState> emit,
  ) async {
    emit(DebtLoading());
    try {
      String? createdTxId;
      if (event.logTransaction) {
        createdTxId = 'tx_debt_${DateTime.now().millisecondsSinceEpoch}';
        final txType = event.debt.type == DebtType.lent
            ? TransactionType.expense
            : TransactionType.income;
        final category =
            event.category ?? await _resolveDefaultCategory(txType);
        final notePrefix = event.debt.type == DebtType.lent
            ? 'Lent to ${event.debt.personName}'
            : 'Borrowed from ${event.debt.personName}';
        final fullNote = event.debt.note.isNotEmpty
            ? '$notePrefix • ${event.debt.note}'
            : notePrefix;

        final transaction = TransactionModel(
          tId: createdTxId,
          category: category,
          amount: event.debt.totalAmount,
          dateTime: event.debt.date,
          type: txType,
          note: fullNote,
        );
        await _transactionRepository.add(transaction);
      }

      final debtToSave = event.debt.copyWith(transactionId: createdTxId);
      await _repository.add(debtToSave);

      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Debt record added successfully',
      ));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onUpdateDebt(
    UpdateDebt event,
    Emitter<DebtState> emit,
  ) async {
    try {
      await _repository.update(event.debt);
      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Debt record updated successfully',
      ));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onDeleteDebt(
    DeleteDebt event,
    Emitter<DebtState> emit,
  ) async {
    emit(DebtLoading());
    try {
      final debt = _repository.getById(event.debtId);
      if (debt != null && event.deleteLinkedTransactions) {
        // Delete initial linked transaction if any
        if (debt.transactionId != null) {
          final txs = await _transactionRepository.getAll();
          final matching =
              txs.where((t) => t.tId == debt.transactionId).toList();
          if (matching.isNotEmpty) {
            await _transactionRepository.delete(matching.first);
          }
        }
        // Delete settlement transactions if any
        for (final settlement in debt.settlements) {
          if (settlement.transactionId != null) {
            final txs = await _transactionRepository.getAll();
            final matching =
                txs.where((t) => t.tId == settlement.transactionId).toList();
            if (matching.isNotEmpty) {
              await _transactionRepository.delete(matching.first);
            }
          }
        }
      }

      await _repository.delete(event.debtId);
      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Debt record deleted',
      ));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onAddSettlement(
    AddSettlement event,
    Emitter<DebtState> emit,
  ) async {
    try {
      final debt = _repository.getById(event.debtId);
      if (debt == null) return;

      String? createdTxId;
      if (event.logTransaction) {
        createdTxId = 'tx_settle_${DateTime.now().millisecondsSinceEpoch}';
        // When settled:
        // If lent: money comes back in -> Income
        // If borrowed: money goes out to repay -> Expense
        final txType = debt.type == DebtType.lent
            ? TransactionType.income
            : TransactionType.expense;
        final category =
            event.category ?? await _resolveDefaultCategory(txType);
        final notePrefix = debt.type == DebtType.lent
            ? 'Repayment from ${debt.personName}'
            : 'Paid back to ${debt.personName}';
        final fullNote = event.settlement.note.isNotEmpty
            ? '$notePrefix • ${event.settlement.note}'
            : notePrefix;

        final transaction = TransactionModel(
          tId: createdTxId,
          category: category,
          amount: event.settlement.amount,
          dateTime: event.settlement.date,
          type: txType,
          note: fullNote,
        );
        await _transactionRepository.add(transaction);
      }

      final settlementToSave =
          event.settlement.copyWith(transactionId: createdTxId);
      await _repository.addSettlement(event.debtId, settlementToSave);

      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Payment recorded successfully',
      ));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onDeleteSettlement(
    DeleteSettlement event,
    Emitter<DebtState> emit,
  ) async {
    try {
      final debt = _repository.getById(event.debtId);
      if (debt != null && event.deleteLinkedTransaction) {
        final settlement =
            debt.settlements.firstWhere((s) => s.id == event.settlementId);
        if (settlement.transactionId != null) {
          final txs = await _transactionRepository.getAll();
          final matching =
              txs.where((t) => t.tId == settlement.transactionId).toList();
          if (matching.isNotEmpty) {
            await _transactionRepository.delete(matching.first);
          }
        }
      }

      await _repository.deleteSettlement(event.debtId, event.settlementId);
      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Payment removed',
      ));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }
}
