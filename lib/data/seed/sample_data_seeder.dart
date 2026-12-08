import 'package:flutter/foundation.dart';
import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/repositories/account_repository.dart';
import 'package:finora/data/repositories/budget_repository.dart';
import 'package:finora/data/repositories/category_repository.dart';
import 'package:finora/data/repositories/debt_repository.dart';
import 'package:finora/data/repositories/goal_repository.dart';
import 'package:finora/data/repositories/recurring_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';

class SampleDataSeeder {
  SampleDataSeeder._();

  static Future<void> seedSampleData({
    required CategoryRepository categoryRepository,
    required BudgetRepository budgetRepository,
    required TransactionRepository transactionRepository,
    RecurringRepository? recurringRepository,
    DebtRepository? debtRepository,
    AccountRepository? accountRepository,
    GoalRepository? goalRepository,
  }) async {
    if (!kDebugMode) {
      throw StateError('SampleDataSeeder is restricted to debug builds.');
    }

    // 1. Clear everything
    await transactionRepository.clearAll();
    await budgetRepository.clearAll();
    await categoryRepository.clearAll();
    if (recurringRepository != null) {
      await recurringRepository.clearAll();
    }
    if (debtRepository != null) {
      await debtRepository.clearAll();
    }
    if (accountRepository != null) {
      await accountRepository.clearAll();
    }
    if (goalRepository != null) {
      await goalRepository.clearAll();
    }

    // 2. Add custom/default categories (similar to default_categories but let's insert them and hold references)
    final categories = [
      CategoryModel(
        cId: 'cat_food',
        title: 'Food & Dining',
        iconIndex: 0,
        color: categoryColorSwatches[2].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_groceries',
        title: 'Groceries',
        iconIndex: 41,
        color: categoryColorSwatches[5].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_fuel',
        title: 'Fuel / Petrol',
        iconIndex: 32,
        color: categoryColorSwatches[10].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_travel',
        title: 'Transport & Travel',
        iconIndex: 4,
        color: categoryColorSwatches[0].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_rent',
        title: 'Rent & Housing',
        iconIndex: 7,
        color: categoryColorSwatches[8].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_bills',
        title: 'Bills & Utilities',
        iconIndex: 42,
        color: categoryColorSwatches[7].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_internet',
        title: 'Internet & Mobile',
        iconIndex: 47,
        color: categoryColorSwatches[9].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_subscriptions',
        title: 'Subscriptions & OTT',
        iconIndex: 53,
        color: categoryColorSwatches[6].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_shopping',
        title: 'Shopping',
        iconIndex: 1,
        color: categoryColorSwatches[3].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_health',
        title: 'Health & Medical',
        iconIndex: 6,
        color: categoryColorSwatches[4].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_entertainment',
        title: 'Entertainment',
        iconIndex: 3,
        color: categoryColorSwatches[3].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_education',
        title: 'Education & Courses',
        iconIndex: 66,
        color: categoryColorSwatches[0].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_personal_care',
        title: 'Personal Care & Salon',
        iconIndex: 63,
        color: categoryColorSwatches[5].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_fitness',
        title: 'Fitness & Gym',
        iconIndex: 60,
        color: categoryColorSwatches[10].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_insurance',
        title: 'Insurance & EMI',
        iconIndex: 10,
        color: categoryColorSwatches[11].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_lending',
        title: 'Lending & Friends',
        iconIndex: 16,
        color: categoryColorSwatches[8].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_gifts',
        title: 'Gifts & Donations',
        iconIndex: 14,
        color: categoryColorSwatches[6].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'cat_salary',
        title: 'Salary',
        iconIndex: 18,
        color: categoryColorSwatches[1].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_freelance',
        title: 'Freelance & Side Gig',
        iconIndex: 20,
        color: categoryColorSwatches[0].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_investment',
        title: 'Investments & Returns',
        iconIndex: 17,
        color: categoryColorSwatches[9].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_rental_income',
        title: 'Rental Income',
        iconIndex: 72,
        color: categoryColorSwatches[8].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_business',
        title: 'Business & Sales',
        iconIndex: 19,
        color: categoryColorSwatches[7].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_interest',
        title: 'Interest & Dividends',
        iconIndex: 15,
        color: categoryColorSwatches[5].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_borrowing',
        title: 'Borrowing & Friends',
        iconIndex: 16,
        color: categoryColorSwatches[4].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'cat_rewards',
        title: 'Cashback & Rewards',
        iconIndex: 69,
        color: categoryColorSwatches[10].toARGB32(),
        type: TransactionType.income,
      ),
    ];

    for (final cat in categories) {
      await categoryRepository.add(cat);
    }

    // 3. Add budgets
    // Total budget: 1800
    await budgetRepository
        .add(BudgetModel(bId: 'b_total', categoryId: null, amountLimit: 1800));
    // Food budget: 500
    await budgetRepository.add(
        BudgetModel(bId: 'b_food', categoryId: 'cat_food', amountLimit: 500));
    // Travel budget: 300
    await budgetRepository.add(BudgetModel(
        bId: 'b_travel', categoryId: 'cat_travel', amountLimit: 300));
    // Entertainment budget: 200
    await budgetRepository.add(BudgetModel(
        bId: 'b_ent', categoryId: 'cat_entertainment', amountLimit: 200));

    // 4. Add transactions spread over the last 15 days relative to now
    final now = DateTime.now();

    final txData = [
      // Income
      _TxItem(
          type: TransactionType.income,
          categoryId: 'cat_salary',
          amount: 3500.0,
          daysAgo: 14,
          note: 'Monthly Salary'),
      _TxItem(
          type: TransactionType.income,
          categoryId: 'cat_freelance',
          amount: 650.0,
          daysAgo: 8,
          note: 'Website design project'),
      _TxItem(
          type: TransactionType.income,
          categoryId: 'cat_investment',
          amount: 120.0,
          daysAgo: 3,
          note: 'Dividend payout'),

      // Food expenses
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 14.50,
          daysAgo: 0,
          note: 'Breakfast & coffee'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 22.00,
          daysAgo: 0,
          note: 'Office lunch'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 8.50,
          daysAgo: 0,
          note: 'Evening tea snack'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 15.00,
          daysAgo: 0,
          note: 'Uber taxi ride'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_shopping',
          amount: 35.00,
          daysAgo: 0,
          note: 'Grocery essentials'),
      _TxItem(
          type: TransactionType.income,
          categoryId: 'cat_freelance',
          amount: 80.00,
          daysAgo: 0,
          note: 'Consultation bonus'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 45.50,
          daysAgo: 14,
          note: 'Weekly groceries'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 12.00,
          daysAgo: 13,
          note: 'Lunch at McDonald\'s'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 6.50,
          daysAgo: 12,
          note: 'Starbucks coffee'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 55.00,
          daysAgo: 10,
          note: 'Dinner with friends'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 38.20,
          daysAgo: 8,
          note: 'Supermarket grocery'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 15.00,
          daysAgo: 6,
          note: 'Lunch box'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 8.00,
          daysAgo: 4,
          note: 'Boba tea'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 62.10,
          daysAgo: 2,
          note: 'Steak house dinner'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 18.50,
          daysAgo: 0,
          note: 'Breakfast & coffee'),

      // Travel expenses
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 15.00,
          daysAgo: 14,
          note: 'Bus pass'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 45.00,
          daysAgo: 11,
          note: 'Fuel refuel'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 18.50,
          daysAgo: 9,
          note: 'Uber ride'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 48.00,
          daysAgo: 5,
          note: 'Car wash & petrol'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 22.00,
          daysAgo: 1,
          note: 'Taxi to downtown'),

      // Shopping expenses
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_shopping',
          amount: 89.90,
          daysAgo: 12,
          note: 'Winter jacket'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_shopping',
          amount: 120.00,
          daysAgo: 7,
          note: 'Running shoes'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_shopping',
          amount: 24.50,
          daysAgo: 5,
          note: 'Book from Amazon'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_shopping',
          amount: 15.00,
          daysAgo: 2,
          note: 'Office stationery'),

      // Bills
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_bills',
          amount: 85.00,
          daysAgo: 13,
          note: 'Electricity bill'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_bills',
          amount: 45.00,
          daysAgo: 10,
          note: 'Mobile internet subscription'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_bills',
          amount: 35.00,
          daysAgo: 1,
          note: 'Water bill'),

      // Health
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_health',
          amount: 24.00,
          daysAgo: 11,
          note: 'Vitamins & pharmacy'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_health',
          amount: 75.00,
          daysAgo: 4,
          note: 'Eye checkup clinic'),

      // Entertainment
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_entertainment',
          amount: 14.99,
          daysAgo: 13,
          note: 'Netflix subscription'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_entertainment',
          amount: 28.00,
          daysAgo: 9,
          note: 'Cinema tickets'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_entertainment',
          amount: 55.00,
          daysAgo: 6,
          note: 'Amusement park entry'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_entertainment',
          amount: 12.00,
          daysAgo: 3,
          note: 'Mobile game purchase'),

      // Earlier months in the year for Year-in-Review & Trends
      _TxItem(
          type: TransactionType.income,
          categoryId: 'cat_salary',
          amount: 45000.00,
          daysAgo: 40,
          note: 'Previous month salary'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_rent',
          amount: 12000.00,
          daysAgo: 42,
          note: 'Monthly house rent'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_food',
          amount: 4200.00,
          daysAgo: 45,
          note: 'Dining & snacks'),
      _TxItem(
          type: TransactionType.income,
          categoryId: 'cat_salary',
          amount: 45000.00,
          daysAgo: 70,
          note: 'Earlier month salary'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_shopping',
          amount: 18500.00,
          daysAgo: 75,
          note: 'Festival & electronics shopping'),
      _TxItem(
          type: TransactionType.expense,
          categoryId: 'cat_travel',
          amount: 6500.00,
          daysAgo: 80,
          note: 'Weekend train & hotel'),
    ];

    int idCounter = 1;
    for (final item in txData) {
      final category = categories.firstWhere((c) => c.cId == item.categoryId);
      String? accountId;
      if (accountRepository != null) {
        if (item.type == TransactionType.income) {
          accountId = 'acc_bank';
        } else {
          accountId = switch (item.categoryId) {
            'cat_bills' || 'cat_rent' || 'cat_health' => 'acc_bank',
            'cat_shopping' || 'cat_entertainment' => 'acc_card',
            'cat_food' || 'cat_groceries' || 'cat_fuel' => 'acc_upi',
            _ => 'acc_cash',
          };
        }
      }
      final transaction = TransactionModel(
        tId: 't_sample_${idCounter++}',
        category: category,
        amount: item.amount,
        dateTime: now.subtract(Duration(days: item.daysAgo)),
        type: item.type,
        note: item.note,
        accountId: accountId,
      );
      await transactionRepository.add(transaction);
    }

    // 5. Seed sample recurring subscriptions
    if (recurringRepository != null) {
      final billsCategory = categories.firstWhere(
        (c) => c.cId == 'cat_bills',
        orElse: () => categories.first,
      );
      final entertainmentCategory = categories.firstWhere(
        (c) => c.cId == 'cat_entertainment',
        orElse: () => categories.first,
      );

      final sampleRecurring = [
        RecurringTransactionModel(
          rId: 'rec_sample_electricity',
          title: 'Electricity Bill',
          amount: 850,
          type: TransactionType.expense,
          category: billsCategory,
          frequency: RecurrenceFrequency.monthly,
          startDate: now.subtract(const Duration(days: 90)),
          nextDueDate: now, // Due Today!
          autoLog: false,
          isActive: true,
          note: 'Power utility',
        ),
        RecurringTransactionModel(
          rId: 'rec_sample_netflix',
          title: 'Netflix Premium',
          amount: 649,
          type: TransactionType.expense,
          category: entertainmentCategory,
          frequency: RecurrenceFrequency.monthly,
          startDate: now.subtract(const Duration(days: 60)),
          nextDueDate: now.add(const Duration(days: 2)), // Upcoming (2 days)
          autoLog: false,
          isActive: true,
          note: '4K Family Plan',
        ),
        RecurringTransactionModel(
          rId: 'rec_sample_spotify',
          title: 'Spotify Premium',
          amount: 119,
          type: TransactionType.expense,
          category: entertainmentCategory,
          frequency: RecurrenceFrequency.monthly,
          startDate: now.subtract(const Duration(days: 90)),
          nextDueDate: now.add(const Duration(days: 8)),
          autoLog: false,
          isActive: true,
          note: 'Individual',
        ),
        RecurringTransactionModel(
          rId: 'rec_sample_gym',
          title: 'Gym Membership',
          amount: 1500,
          type: TransactionType.expense,
          category: categories.firstWhere((c) => c.cId == 'cat_health',
              orElse: () => categories.first),
          frequency: RecurrenceFrequency.monthly,
          startDate: now.subtract(const Duration(days: 180)),
          nextDueDate: now.add(const Duration(days: 12)),
          autoLog: false,
          isActive: false, // Paused test case
          note: 'Paused for holiday',
        ),
        RecurringTransactionModel(
          rId: 'rec_sample_wifi',
          title: 'Fiber Internet',
          amount: 999,
          type: TransactionType.expense,
          category: billsCategory,
          frequency: RecurrenceFrequency.monthly,
          startDate: now.subtract(const Duration(days: 120)),
          nextDueDate: now.add(const Duration(days: 15)),
          autoLog: false,
          isActive: true,
          note: '100 Mbps Unlimited',
        ),
      ];

      for (final rec in sampleRecurring) {
        await recurringRepository.addRecurring(rec);
      }
    }

    // 5. Add sample debts & settlements
    if (debtRepository != null) {
      final sampleDebts = [
        DebtModel(
          id: 'debt_sample_rahul',
          personName: 'Rahul Sharma',
          type: DebtType.lent,
          totalAmount: 1500,
          date: now.subtract(const Duration(days: 10)),
          dueDate: now.add(const Duration(days: 5)),
          note: 'Dinner & cab split from weekend trip',
          settlements: [
            DebtSettlementModel(
              id: 'settle_sample_rahul_1',
              amount: 500,
              date: now.subtract(const Duration(days: 3)),
              note: 'UPI transfer for dinner share',
            ),
          ],
          isSettled: false,
        ),
        DebtModel(
          id: 'debt_sample_alex',
          personName: 'Alex Mercer',
          type: DebtType.borrowed,
          totalAmount: 850,
          date: now.subtract(const Duration(days: 7)),
          dueDate: now.add(const Duration(days: 3)),
          note: 'Bought concert tickets on my behalf',
          settlements: [],
          isSettled: false,
        ),
        DebtModel(
          id: 'debt_sample_priya',
          personName: 'Priya Patel',
          type: DebtType.lent,
          totalAmount: 2000,
          date: now.subtract(const Duration(days: 25)),
          dueDate: now.subtract(const Duration(days: 5)), // Overdue
          note: 'College books and course materials',
          settlements: [
            DebtSettlementModel(
              id: 'settle_sample_priya_1',
              amount: 1000,
              date: now.subtract(const Duration(days: 12)),
              note: 'Part 1 payback',
            ),
          ],
          isSettled: false,
        ),
        DebtModel(
          id: 'debt_sample_vikram',
          personName: 'Vikram Singh',
          type: DebtType.lent,
          totalAmount: 1200,
          date: now.subtract(const Duration(days: 30)),
          dueDate: now.subtract(const Duration(days: 10)),
          note: 'Emergency grocery split',
          settlements: [
            DebtSettlementModel(
              id: 'settle_sample_vikram_1',
              amount: 1200,
              date: now.subtract(const Duration(days: 15)),
              note: 'Full settlement via GPay',
            ),
          ],
          isSettled: true, // Fully settled
        ),
      ];

      for (final debt in sampleDebts) {
        await debtRepository.add(debt);
      }
    }

    // 6. Seed sample accounts & transfers
    if (accountRepository != null) {
      final sampleAccounts = [
        AccountModel(
          id: 'acc_cash',
          name: 'Cash',
          type: AccountType.cash,
          initialBalance: 4500,
          color: categoryColorSwatches[4].toARGB32(),
          iconIndex: 0,
          isDefault: true,
        ),
        AccountModel(
          id: 'acc_bank',
          name: 'HDFC Bank',
          type: AccountType.bank,
          initialBalance: 42000,
          color: categoryColorSwatches[0].toARGB32(),
          iconIndex: 1,
          isDefault: false,
        ),
        AccountModel(
          id: 'acc_upi',
          name: 'UPI Wallet',
          type: AccountType.upi,
          initialBalance: 6500,
          color: categoryColorSwatches[3].toARGB32(),
          iconIndex: 2,
          isDefault: false,
        ),
        AccountModel(
          id: 'acc_card',
          name: 'Credit Card',
          type: AccountType.creditCard,
          initialBalance: 0,
          color: categoryColorSwatches[2].toARGB32(),
          iconIndex: 3,
          isDefault: false,
          creditLimit: 50000,
        ),
      ];
      for (final account in sampleAccounts) {
        await accountRepository.add(account);
      }

      final now = DateTime.now();
      final transferCategory = categories.first;
      await transactionRepository.add(
        TransactionModel(
          tId: 'tx_sample_transfer_1',
          category: transferCategory,
          type: TransactionType.transfer,
          amount: 3000,
          dateTime: now.subtract(const Duration(days: 3)),
          note: 'ATM withdrawal to Cash',
          accountId: 'acc_bank',
          toAccountId: 'acc_cash',
        ),
      );
      await transactionRepository.add(
        TransactionModel(
          tId: 'tx_sample_transfer_2',
          category: transferCategory,
          type: TransactionType.transfer,
          amount: 2500,
          dateTime: now.subtract(const Duration(days: 1)),
          note: 'Top up UPI wallet',
          accountId: 'acc_bank',
          toAccountId: 'acc_upi',
        ),
      );
      await transactionRepository.add(
        TransactionModel(
          tId: 'tx_sample_transfer_2',
          category: categories.first,
          type: TransactionType.transfer,
          amount: 1200,
          dateTime: now.subtract(const Duration(days: 12)),
          note: 'Cash withdrawal from UPI',
          accountId: 'acc_upi',
          toAccountId: 'acc_cash',
        ),
      );
      await transactionRepository.add(
        TransactionModel(
          tId: 'tx_sample_link_1',
          category: categories.firstWhere(
            (c) => c.cId == 'cat_shopping',
            orElse: () => categories.first,
          ),
          type: TransactionType.expense,
          amount: 1499,
          dateTime: now.subtract(const Duration(hours: 3)),
          note: 'Headphones order https://example.com/invoice/1042',
          accountId: 'acc_upi',
        ),
      );
    }

    // 7. Seed sample savings goals
    if (goalRepository != null) {
      final now = DateTime.now();
      final sampleGoals = [
        SavingsGoalModel(
          id: 'goal_sample_emergency',
          title: 'Emergency Fund',
          targetAmount: 50000,
          targetDate: now.add(const Duration(days: 180)),
          iconIndex: 0,
          color: categoryColorSwatches[4].toARGB32(),
          linkedAccountId: 'acc_bank',
          createdAt: now.subtract(const Duration(days: 45)),
          contributions: [
            GoalContributionModel(
              id: 'gc_1',
              amount: 15000,
              date: now.subtract(const Duration(days: 30)),
              note: 'Initial deposit',
              accountId: 'acc_bank',
            ),
            GoalContributionModel(
              id: 'gc_2',
              amount: 12000,
              date: now.subtract(const Duration(days: 7)),
              note: 'Monthly allocation',
              accountId: 'acc_bank',
            ),
          ],
        ),
        SavingsGoalModel(
          id: 'goal_sample_phone',
          title: 'New Phone',
          targetAmount: 30000,
          targetDate: now.add(const Duration(days: 90)),
          iconIndex: 1,
          color: categoryColorSwatches[0].toARGB32(),
          linkedAccountId: 'acc_upi',
          createdAt: now.subtract(const Duration(days: 20)),
          contributions: [
            GoalContributionModel(
              id: 'gc_3',
              amount: 18000,
              date: now.subtract(const Duration(days: 10)),
              note: 'Bonus savings',
              accountId: 'acc_upi',
            ),
          ],
        ),
        SavingsGoalModel(
          id: 'goal_sample_trip',
          title: 'Goa Vacation',
          targetAmount: 15000,
          targetDate: now.add(const Duration(days: 45)),
          iconIndex: 2,
          color: categoryColorSwatches[10].toARGB32(),
          createdAt: now.subtract(const Duration(days: 15)),
          contributions: [
            GoalContributionModel(
              id: 'gc_4',
              amount: 15000,
              date: now.subtract(const Duration(days: 2)),
              note: 'Goal completed!',
            ),
          ],
          isCompleted: true,
        ),
      ];
      for (final goal in sampleGoals) {
        await goalRepository.add(goal);
      }
    }
  }
}

class _TxItem {
  final TransactionType type;
  final String categoryId;
  final double amount;
  final int daysAgo;
  final String note;

  _TxItem({
    required this.type,
    required this.categoryId,
    required this.amount,
    required this.daysAgo,
    required this.note,
  });
}
