import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/budgets/utils/budget_helpers.dart';
import 'package:finora/features/budgets/widgets/budget_progress_section.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/utils/transaction_filters.dart';

class BudgetProgressLoader extends StatelessWidget {
  const BudgetProgressLoader({
    super.key,
    this.compact = false,
    this.periodFilters,
    this.monthlyViewOnly = false,
  });

  final bool compact;
  final TransactionFilters? periodFilters;
  final bool monthlyViewOnly;

  bool _supportsPeriod(TransactionFilters filters) {
    return switch (filters.dateFilter) {
      TransactionDateFilter.customMonth => filters.customMonth != null,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    final effectiveFilters = periodFilters ?? BudgetHelpers.monthlyFilters;
    if (monthlyViewOnly && !_supportsPeriod(effectiveFilters)) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<BudgetBloc, BudgetState>(
      builder: (context, budgetState) {
        final budgets = budgetsFromState(budgetState) ?? [];
        if (budgets.isEmpty) return const SizedBox.shrink();

        return BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, transactionState) {
            final transactions = switch (transactionState) {
              TransactionLoaded(:final transactions) => transactions,
              TransactionSuccess(:final transactions) => transactions,
              _ => <TransactionModel>[],
            };

            final categories = switch (context.watch<CategoryBloc>().state) {
              CategoryLoaded(:final categories) => categories,
              CategorySuccess(:final categories) => categories,
              _ => <CategoryModel>[],
            };

            final progress = BudgetHelpers.computeProgress(
              budgets: budgets,
              transactions: transactions,
              categories: categories,
              periodFilters: effectiveFilters,
            );

            return BudgetProgressSection(
              progress: progress,
              compact: compact,
            );
          },
        );
      },
    );
  }
}
