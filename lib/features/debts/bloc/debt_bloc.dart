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
    } catch (_) {
      emit(DebtError('Unable to load debt records. Please try again.'));
    }
  }

  Future<void> _onAddDebt(
    AddDebt event,
    Emitter<DebtState> emit,
  ) async {
    TransactionModel? createdTransaction;
    try {
      if (event.logTransaction) {
        final createdTxId = 'tx_debt_${DateTime.now().millisecondsSinceEpoch}';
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

        createdTransaction = TransactionModel(
          tId: createdTxId,
          category: category,
          amount: event.debt.totalAmount,
          dateTime: event.debt.date,
          type: txType,
          note: fullNote,
        );
        await _transactionRepository.add(createdTransaction);
      }

      final debtToSave = event.debt.copyWith(
        transactionId: createdTransaction?.tId,
      );
      try {
        await _repository.add(debtToSave);
      } catch (_) {
        if (createdTransaction != null) {
          await _transactionRepository.delete(createdTransaction);
        }
        rethrow;
      }

      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Debt record added successfully',
      ));
    } catch (_) {
      emit(DebtError('Unable to save debt record. Please try again.'));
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
    } catch (_) {
      emit(DebtError('Unable to update debt record. Please try again.'));
    }
  }

  Future<void> _onDeleteDebt(
    DeleteDebt event,
    Emitter<DebtState> emit,
  ) async {
    final deletedTransactions = <TransactionModel>[];
    try {
      final debt = _repository.getById(event.debtId);
      if (debt != null && event.deleteLinkedTransactions) {
        final linkedIds = <String>{
          if (debt.transactionId != null) debt.transactionId!,
          for (final s in debt.settlements)
            if (s.transactionId != null) s.transactionId!,
        };
        if (linkedIds.isNotEmpty) {
          final txs = await _transactionRepository.getAll();
          for (final tx in txs) {
            if (linkedIds.contains(tx.tId)) {
              await _transactionRepository.delete(tx);
              deletedTransactions.add(tx);
            }
          }
        }
      }

      try {
        await _repository.delete(event.debtId);
      } catch (_) {
        for (final tx in deletedTransactions) {
          await _transactionRepository.add(tx);
        }
        rethrow;
      }

      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Debt record deleted',
      ));
    } catch (_) {
      emit(DebtError('Unable to delete debt record. Please try again.'));
    }
  }

  Future<void> _onAddSettlement(
    AddSettlement event,
    Emitter<DebtState> emit,
  ) async {
    TransactionModel? createdTransaction;
    try {
      final debt = _repository.getById(event.debtId);
      if (debt == null) {
        emit(DebtError('Debt record not found.'));
        return;
      }

      if (event.logTransaction) {
        final createdTxId =
            'tx_settle_${DateTime.now().millisecondsSinceEpoch}';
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

        createdTransaction = TransactionModel(
          tId: createdTxId,
          category: category,
          amount: event.settlement.amount,
          dateTime: event.settlement.date,
          type: txType,
          note: fullNote,
        );
        await _transactionRepository.add(createdTransaction);
      }

      final settlementToSave = event.settlement.copyWith(
        transactionId: createdTransaction?.tId,
      );
      try {
        await _repository.addSettlement(event.debtId, settlementToSave);
      } catch (_) {
        if (createdTransaction != null) {
          await _transactionRepository.delete(createdTransaction);
        }
        rethrow;
      }

      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Payment recorded successfully',
      ));
    } catch (_) {
      emit(DebtError('Unable to record payment. Please try again.'));
    }
  }

  Future<void> _onDeleteSettlement(
    DeleteSettlement event,
    Emitter<DebtState> emit,
  ) async {
    TransactionModel? deletedTransaction;
    try {
      final debt = _repository.getById(event.debtId);
      if (debt != null && event.deleteLinkedTransaction) {
        final settlement = debt.settlements
            .where((s) => s.id == event.settlementId)
            .firstOrNull;
        if (settlement?.transactionId != null) {
          final txs = await _transactionRepository.getAll();
          final matching = txs
              .where((t) => t.tId == settlement!.transactionId)
              .firstOrNull;
          if (matching != null) {
            await _transactionRepository.delete(matching);
            deletedTransaction = matching;
          }
        }
      }

      try {
        await _repository.deleteSettlement(event.debtId, event.settlementId);
      } catch (_) {
        if (deletedTransaction != null) {
          await _transactionRepository.add(deletedTransaction);
        }
        rethrow;
      }

      final debts = _repository.getAll();
      final summary = _repository.getSummary();
      emit(DebtSuccess(
        debts: debts,
        summary: summary,
        message: 'Payment removed',
      ));
    } catch (_) {
      emit(DebtError('Unable to remove payment. Please try again.'));
    }
  }
}
