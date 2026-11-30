import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:finora/data/datasources/budget_local_datasource.dart';
import 'package:finora/data/datasources/category_local_datasource.dart';
import 'package:finora/data/datasources/debt_local_datasource.dart';
import 'package:finora/data/datasources/transaction_local_datasource.dart';
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/budget_repository.dart';
import 'package:finora/data/repositories/category_repository.dart';
import 'package:finora/data/repositories/debt_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';

void main() {
  late Directory tempDir;
  late Box<TransactionModel> transactionBox;
  late Box<CategoryModel> categoryBox;
  late Box<BudgetModel> budgetBox;
  late Box<DebtModel> debtBox;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('finora_loading_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(DebtTypeAdapter());
    Hive.registerAdapter(DebtSettlementModelAdapter());
    Hive.registerAdapter(DebtModelAdapter());
    transactionBox = await Hive.openBox<TransactionModel>('transactions');
    categoryBox = await Hive.openBox<CategoryModel>('categories');
    budgetBox = await Hive.openBox<BudgetModel>('budgets');
    debtBox = await Hive.openBox<DebtModel>('debts');
  });

  tearDownAll(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  setUp(() async {
    await transactionBox.clear();
    await categoryBox.clear();
    await budgetBox.clear();
    await debtBox.clear();
  });

  test('TransactionBloc emits Loading on load but not on add', () async {
    final repository = TransactionRepository(
      datasource: TransactionLocalDatasource(box: transactionBox),
    );
    final bloc = TransactionBloc(repository: repository);
    final states = <TransactionState>[];
    final subscription = bloc.stream.listen(states.add);

    await bloc.stream.firstWhere((state) => state is TransactionLoaded);
    expect(states.whereType<TransactionLoading>(), hasLength(1));

    states.clear();
    bloc.add(
      AddTransaction(
        TransactionModel(
          tId: 'tx_test',
          category: _category(),
          amount: 10,
          dateTime: DateTime(2026),
          type: TransactionType.expense,
        ),
      ),
    );
    await bloc.stream.firstWhere((state) => state is TransactionSuccess);
    expect(states.whereType<TransactionLoading>(), isEmpty);
    expect(states.last, isA<TransactionSuccess>());

    await subscription.cancel();
    await bloc.close();
  });

  test('BudgetBloc emits Loading on load but not on add', () async {
    final repository = BudgetRepository(
      datasource: BudgetLocalDatasource(box: budgetBox),
    );
    final bloc = BudgetBloc(repository: repository);
    final states = <BudgetState>[];
    final subscription = bloc.stream.listen(states.add);

    await bloc.stream.firstWhere((state) => state is BudgetLoaded);
    expect(states.whereType<BudgetLoading>(), hasLength(1));

    states.clear();
    bloc.add(
      AddBudget(
        BudgetModel(bId: 'budget_test', amountLimit: 100),
      ),
    );
    await bloc.stream.firstWhere((state) => state is BudgetSuccess);
    expect(states.whereType<BudgetLoading>(), isEmpty);
    expect(states.last, isA<BudgetSuccess>());

    await subscription.cancel();
    await bloc.close();
  });

  test('CategoryBloc emits Loading on load but not on add', () async {
    final transactionRepository = TransactionRepository(
      datasource: TransactionLocalDatasource(box: transactionBox),
    );
    final budgetRepository = BudgetRepository(
      datasource: BudgetLocalDatasource(box: budgetBox),
    );
    final repository = CategoryRepository(
      datasource: CategoryLocalDatasource(box: categoryBox),
    );
    final bloc = CategoryBloc(
      repository: repository,
      transactionRepository: transactionRepository,
      budgetRepository: budgetRepository,
    );
    final states = <CategoryState>[];
    final subscription = bloc.stream.listen(states.add);

    await bloc.stream.firstWhere((state) => state is CategoryLoaded);
    expect(states.whereType<CategoryLoading>(), hasLength(1));

    states.clear();
    bloc.add(AddCategory(_category()));
    await bloc.stream.firstWhere((state) => state is CategorySuccess);
    expect(states.whereType<CategoryLoading>(), isEmpty);
    expect(states.last, isA<CategorySuccess>());

    await subscription.cancel();
    await bloc.close();
  });

  test('DebtBloc emits Loading on load but not on add', () async {
    final transactionRepository = TransactionRepository(
      datasource: TransactionLocalDatasource(box: transactionBox),
    );
    final categoryRepository = CategoryRepository(
      datasource: CategoryLocalDatasource(box: categoryBox),
    );
    final repository = DebtRepository(
      datasource: DebtLocalDatasource(box: debtBox),
    );
    final bloc = DebtBloc(
      repository: repository,
      transactionRepository: transactionRepository,
      categoryRepository: categoryRepository,
    );
    final states = <DebtState>[];
    final subscription = bloc.stream.listen(states.add);

    await bloc.stream.firstWhere((state) => state is DebtLoaded);
    expect(states.whereType<DebtLoading>(), hasLength(1));

    states.clear();
    bloc.add(
      AddDebt(
        debt: DebtModel(
          id: 'debt_test',
          personName: 'Test',
          type: DebtType.lent,
          totalAmount: 50,
          date: DateTime(2026),
        ),
        logTransaction: false,
      ),
    );
    await bloc.stream.firstWhere((state) => state is DebtSuccess);
    expect(states.whereType<DebtLoading>(), isEmpty);
    expect(states.last, isA<DebtSuccess>());

    await subscription.cancel();
    await bloc.close();
  });
}

CategoryModel _category() => CategoryModel(
      cId: 'cat_test',
      title: 'Test',
      iconIndex: 0,
      color: 0,
    );
