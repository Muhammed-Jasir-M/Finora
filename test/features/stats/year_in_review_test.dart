import 'package:flutter_test/flutter_test.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/stats/widgets/year_in_review_card.dart';

void main() {
  test('YearInReviewSummary computes saved, top month, and excludes transfers',
      () {
    final salary = CategoryModel(
      cId: 'c_sal',
      title: 'Salary',
      iconIndex: 0,
      color: 0xFF10B981,
      type: TransactionType.income,
    );
    final food = CategoryModel(
      cId: 'c_food',
      title: 'Food',
      iconIndex: 1,
      color: 0xFFB3542B,
      type: TransactionType.expense,
    );

    final txs = [
      TransactionModel(
        tId: '1',
        category: salary,
        type: TransactionType.income,
        amount: 10000,
        dateTime: DateTime(2026, 2, 1),
        note: '',
      ),
      TransactionModel(
        tId: '2',
        category: food,
        type: TransactionType.expense,
        amount: 1500,
        dateTime: DateTime(2026, 2, 10),
        note: '',
      ),
      TransactionModel(
        tId: '3',
        category: food,
        type: TransactionType.expense,
        amount: 3000,
        dateTime: DateTime(2026, 5, 12),
        note: '',
      ),
      // Transfer must be excluded
      TransactionModel(
        tId: '4',
        category: food,
        type: TransactionType.transfer,
        amount: 5000,
        dateTime: DateTime(2026, 5, 15),
        note: '',
        accountId: 'a1',
        toAccountId: 'a2',
      ),
    ];

    final goals = [
      SavingsGoalModel(
        id: 'g1',
        title: 'Trip',
        targetAmount: 1000,
        iconIndex: 0,
        color: 0xFF00B2E7,
        createdAt: DateTime(2026, 1, 1),
        contributions: [
          GoalContributionModel(
            id: 'c1',
            amount: 1000,
            date: DateTime(2026, 3, 1),
          ),
        ],
        isCompleted: true,
      ),
    ];

    final summary = YearInReviewSummary.compute(
      transactions: txs,
      goals: goals,
      year: 2026,
    );

    expect(summary.totalIncome, 10000);
    expect(summary.totalExpense, 4500);
    expect(summary.totalSaved, 5500);
    expect(summary.highestSpendMonthLabel, 'May');
    expect(summary.highestSpendAmount, 3000);
    expect(summary.completedGoalsCount, 1);
  });
}
