import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/repositories/category_repository.dart';

class DefaultCategoriesSeeder {
  DefaultCategoriesSeeder._();

  static Future<void> seedIfEmpty({
    required CategoryRepository categoryRepository,
  }) async {
    final existing = await categoryRepository.getAll();
    if (existing.isEmpty) {
      for (final category in _defaults()) {
        await categoryRepository.add(category);
      }
      return;
    }

    // Ensure essential daily/monthly categories exist even if the user started earlier
    final existingTitles =
        existing.map((c) => c.title.toLowerCase().trim()).toSet();
    for (final category in _defaults()) {
      final normalized = category.title.toLowerCase().trim();
      final hasMatch = existingTitles.any((t) =>
          t == normalized ||
          t.startsWith(normalized) ||
          normalized.startsWith(t) ||
          (t.contains('food') && normalized.contains('food')) ||
          (t.contains('travel') && normalized.contains('travel')) ||
          (t.contains('bill') && normalized.contains('bill')));
      if (!hasMatch) {
        await categoryRepository.add(category);
      }
    }
  }

  static List<CategoryModel> _defaults() {
    return [
      // --- DAILY & FOOD ---
      CategoryModel(
        cId: 'default_food',
        title: 'Food & Dining',
        iconIndex: 0,
        color: categoryColorSwatches[2].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_groceries',
        title: 'Groceries',
        iconIndex: 41,
        color: categoryColorSwatches[5].toARGB32(),
        type: TransactionType.expense,
      ),

      // --- TRANSPORTATION ---
      CategoryModel(
        cId: 'default_fuel',
        title: 'Fuel / Petrol',
        iconIndex: 32,
        color: categoryColorSwatches[10].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_travel',
        title: 'Transport & Travel',
        iconIndex: 4,
        color: categoryColorSwatches[0].toARGB32(),
        type: TransactionType.expense,
      ),

      // --- HOUSING & UTILITIES (MONTHLY) ---
      CategoryModel(
        cId: 'default_rent',
        title: 'Rent & Housing',
        iconIndex: 7,
        color: categoryColorSwatches[8].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_bills',
        title: 'Bills & Utilities',
        iconIndex: 42,
        color: categoryColorSwatches[7].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_internet',
        title: 'Internet & Mobile',
        iconIndex: 47,
        color: categoryColorSwatches[9].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_subscriptions',
        title: 'Subscriptions & OTT',
        iconIndex: 53,
        color: categoryColorSwatches[6].toARGB32(),
        type: TransactionType.expense,
      ),

      // --- LIFESTYLE & PERSONAL ---
      CategoryModel(
        cId: 'default_shopping',
        title: 'Shopping',
        iconIndex: 1,
        color: categoryColorSwatches[3].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_health',
        title: 'Health & Medical',
        iconIndex: 6,
        color: categoryColorSwatches[4].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_entertainment',
        title: 'Entertainment',
        iconIndex: 3,
        color: categoryColorSwatches[3].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_education',
        title: 'Education & Courses',
        iconIndex: 66,
        color: categoryColorSwatches[0].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_personal_care',
        title: 'Personal Care & Salon',
        iconIndex: 63,
        color: categoryColorSwatches[5].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_fitness',
        title: 'Fitness & Gym',
        iconIndex: 60,
        color: categoryColorSwatches[10].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_insurance',
        title: 'Insurance & EMI',
        iconIndex: 10,
        color: categoryColorSwatches[11].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_lending',
        title: 'Lending & Friends',
        iconIndex: 16,
        color: categoryColorSwatches[8].toARGB32(),
        type: TransactionType.expense,
      ),
      CategoryModel(
        cId: 'default_gifts',
        title: 'Gifts & Donations',
        iconIndex: 14,
        color: categoryColorSwatches[6].toARGB32(),
        type: TransactionType.expense,
      ),

      // --- INCOME CATEGORIES ---
      CategoryModel(
        cId: 'default_salary',
        title: 'Salary',
        iconIndex: 18,
        color: categoryColorSwatches[1].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_freelance',
        title: 'Freelance & Side Gig',
        iconIndex: 20,
        color: categoryColorSwatches[0].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_investment',
        title: 'Investments & Returns',
        iconIndex: 17,
        color: categoryColorSwatches[9].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_rental_income',
        title: 'Rental Income',
        iconIndex: 72,
        color: categoryColorSwatches[8].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_business',
        title: 'Business & Sales',
        iconIndex: 19,
        color: categoryColorSwatches[7].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_interest',
        title: 'Interest & Dividends',
        iconIndex: 15,
        color: categoryColorSwatches[5].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_borrowing',
        title: 'Borrowing & Friends',
        iconIndex: 16,
        color: categoryColorSwatches[4].toARGB32(),
        type: TransactionType.income,
      ),
      CategoryModel(
        cId: 'default_rewards',
        title: 'Cashback & Rewards',
        iconIndex: 69,
        color: categoryColorSwatches[10].toARGB32(),
        type: TransactionType.income,
      ),
    ];
  }
}
