import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/shared/widgets/math_operator_bar.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/transactions/view/widgets/category_picker_sheet.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class AddRecurringScreen extends StatefulWidget {
  const AddRecurringScreen({
    super.key,
    this.item,
  });

  final RecurringTransactionModel? item;

  bool get isEditing => item != null;

  @override
  State<AddRecurringScreen> createState() => _AddRecurringScreenState();
}

class _AddRecurringScreenState extends State<AddRecurringScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _categoryController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  late RecurrenceFrequency _frequency;
  late DateTime _nextDueDate;
  late CategoryModel _selectedCategory;
  late bool _autoLog;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final item = widget.item;

    _titleController = TextEditingController(text: item?.title ?? '');
    _amountController = TextEditingController(
      text: item != null ? item.amount.toStringAsFixed(0) : '',
    );
    _categoryController = TextEditingController(
      text: item?.category.title ?? '',
    );
    _noteController = TextEditingController(text: item?.note ?? '');

    _type = item?.type ?? TransactionType.expense;
    _frequency = item?.frequency ?? RecurrenceFrequency.monthly;
    _nextDueDate = item?.nextDueDate ?? DateTime.now();
    _selectedCategory = item?.category ?? CategoryModel.empty();
    _autoLog = item?.autoLog ?? false;
    _isActive = item?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final bloc = context.read<CategoryBloc>();
    final categories = await ensureCategoriesLoaded(bloc);
    if (!mounted) return;

    final result = await showCategoryPickerSheet(
      context: context,
      categories: categories,
      selectedCategory:
          _selectedCategory == CategoryModel.empty() ? null : _selectedCategory,
      filterType: _type,
    );

    if (!mounted) return;

    if (result is CategoryModel) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedCategory = result;
        _categoryController.text = result.title;
      });
      _formKey.currentState?.validate();
    }
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDueDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );

    if (picked != null) {
      setState(() {
        _nextDueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _nextDueDate.hour,
          _nextDueDate.minute,
        );
      });
    }
  }

  Future<void> _onToggleAutoLog(bool value) async {
    HapticFeedback.lightImpact();
    if (value) {
      // User is enabling Auto-Log: explicitly show the disclaimer
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(
            Icons.info_outline_rounded,
            color: MColors.primary,
            size: 32,
          ),
          title: const Text(
            'Enable Auto-Log?',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: const Text(
            'Auto-log automatically creates a transaction entry in Finora on the scheduled due date.\n\n'
            'Important: Finora does not connect to your bank account or payment provider. Auto-logging records this entry for tracking purposes only and does NOT confirm that actual payment or debit was completed.',
            style: TextStyle(fontSize: 13.5, height: 1.4),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.of(ctx).pop(false),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(true),
              icon: const Icon(Icons.check_circle_outline, size: 16),
              label: const Text('I Understand, Enable'),
            ),
          ],
        ),
      );

      if (confirmed == true && mounted) {
        setState(() => _autoLog = true);
      }
    } else {
      setState(() => _autoLog = false);
    }
  }

  Future<void> _delete() async {
    if (widget.item == null) return;
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Delete subscription?',
      message:
          'This will remove the recurring schedule. Past logged transactions will remain untouched.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    HapticFeedback.lightImpact();
    context.read<RecurringBloc>().add(DeleteRecurring(widget.item!.rId));
    Navigator.of(context).pop();
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    HapticFeedback.lightImpact();
    final amount = MathEvaluator.evaluate(_amountController.text.trim()) ??
        double.parse(_amountController.text.trim());
    final title = _titleController.text.trim();
    final note = _noteController.text.trim();

    final bloc = context.read<RecurringBloc>();

    if (widget.isEditing && widget.item != null) {
      final updated = widget.item!.copyWith(
        title: title,
        amount: amount,
        type: _type,
        category: _selectedCategory,
        frequency: _frequency,
        nextDueDate: _nextDueDate,
        autoLog: _autoLog,
        isActive: _isActive,
        note: note,
      );
      bloc.add(UpdateRecurring(updated));
    } else {
      final newId = DateTime.now().millisecondsSinceEpoch.toString();
      final newItem = RecurringTransactionModel(
        rId: newId,
        title: title,
        amount: amount,
        type: _type,
        category: _selectedCategory,
        frequency: _frequency,
        startDate: DateTime.now(),
        nextDueDate: _nextDueDate,
        autoLog: _autoLog,
        isActive: _isActive,
        note: note,
      );
      bloc.add(AddRecurring(newItem));
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final currencySymbol = CurrencyScope.of(context);
    final isEditing = widget.isEditing;

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: isEditing ? 'Edit Subscription' : 'Add Subscription',
        showBackArrow: true,
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: MColors.expenseRed),
              tooltip: 'Delete',
              onPressed: _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type Toggle
              Row(
                children: [
                  Expanded(
                    child: _TypeChip(
                      label: 'Expense',
                      isSelected: _type == TransactionType.expense,
                      color: MColors.expenseRed,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _type = TransactionType.expense;
                          if (_selectedCategory.type != _type) {
                            _selectedCategory = CategoryModel.empty();
                            _categoryController.clear();
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: _TypeChip(
                      label: 'Income',
                      isSelected: _type == TransactionType.income,
                      color: MColors.incomeGreen,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _type = TransactionType.income;
                          if (_selectedCategory.type != _type) {
                            _selectedCategory = CategoryModel.empty();
                            _categoryController.clear();
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Title
              MTextFormField(
                controller: _titleController,
                label: 'Name / Service *',
                hintText: 'e.g. Netflix, Gym, House Rent, Salary',
                prefixIcon: Icons.subscriptions_outlined,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a name for this recurring item';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Amount
              Text(
                'Amount *',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: MSizes.formLabelSize,
                    ),
              ),
              const SizedBox(height: MSizes.xs),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                validator: (value) {
                  final amount = MathEvaluator.evaluate(value?.trim() ?? '') ??
                      double.tryParse(value?.trim() ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Lato',
                    ),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 4),
                    child: Align(
                      alignment: Alignment.center,
                      widthFactor: 1,
                      child: Text(
                        currencySymbol,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              // Live calculation preview
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _amountController,
                builder: (context, value, _) {
                  final text = value.text.trim();
                  if (!MathEvaluator.hasOperator(text)) {
                    return const SizedBox.shrink();
                  }
                  final evaluated = MathEvaluator.evaluate(text);
                  if (evaluated == null) return const SizedBox.shrink();

                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Center(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _amountController.text =
                              MathEvaluator.formatResult(evaluated);
                          _amountController.selection = TextSelection.collapsed(
                            offset: _amountController.text.length,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: MColors.primary
                                .withValues(alpha: isDark ? 0.18 : 0.10),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: MColors.primary.withValues(alpha: 0.3),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calculate_outlined,
                                size: 14,
                                color: MColors.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '= ${MoneyFormat.amount(evaluated, currencySymbol)}',
                                style: const TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: MColors.primary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(tap to apply)',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: isDark
                                      ? MColors.darkInkSecondary
                                      : MColors.lightInkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: MSizes.sm),
              MathOperatorBar(controller: _amountController),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Category
              MTextFormField(
                controller: _categoryController,
                label: 'Category *',
                hintText: 'Select category',
                readOnly: true,
                prefixIcon: _selectedCategory != CategoryModel.empty()
                    ? getCategoryIcon(_selectedCategory.iconIndex)
                    : Icons.category_outlined,
                onTap: _pickCategory,
                validator: (_) {
                  if (_selectedCategory == CategoryModel.empty()) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Frequency Selector
              Text(
                'Repeat Frequency *',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: MSizes.formLabelSize,
                    ),
              ),
              const SizedBox(height: MSizes.sm),
              Row(
                children: RecurrenceFrequency.values.map((freq) {
                  final isSelected = _frequency == freq;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Material(
                        color: isSelected
                            ? MColors.primary.withValues(alpha: 0.15)
                            : (isDark
                                ? MColors.darkSurfaceSubtle
                                : MColors.lightSurfaceSubtle),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isSelected
                                ? MColors.primary
                                : (isDark
                                    ? MColors.darkBorder
                                    : MColors.lightBorder),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _frequency = freq);
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Center(
                              child: Text(
                                freq.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? MColors.primary
                                      : (isDark
                                          ? MColors.darkInkPrimary
                                          : MColors.lightInkPrimary),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // First / Next Due Date
              MTextFormField(
                label: 'Next Due Date',
                hintText: DateFormat.yMMMMd().format(_nextDueDate),
                prefixIcon: FontAwesomeIcons.calendar.data,
                readOnly: true,
                onTap: _pickDueDate,
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Auto-log Toggle Tile
              Material(
                color: isDark
                    ? MColors.darkSurfaceSubtle
                    : MColors.lightSurfaceSubtle,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: isDark ? MColors.darkBorder : MColors.lightBorder,
                    width: 1.0,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MSizes.md,
                    vertical: MSizes.sm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.autorenew_rounded,
                          size: 20,
                          color: MColors.primary,
                        ),
                      ),
                      const SizedBox(width: MSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Auto-log transaction',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Automatically create transaction on due date',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? MColors.darkInkSecondary
                                    : MColors.lightInkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _autoLog,
                        onChanged: _onToggleAutoLog,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Active / Paused Status Toggle (when editing or creating)
              Material(
                color: isDark
                    ? MColors.darkSurfaceSubtle
                    : MColors.lightSurfaceSubtle,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: isDark ? MColors.darkBorder : MColors.lightBorder,
                    width: 1.0,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MSizes.md,
                    vertical: MSizes.sm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (_isActive ? MColors.incomeGreen : Colors.grey)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _isActive
                              ? Icons.play_circle_outline_rounded
                              : Icons.pause_circle_outline_rounded,
                          size: 20,
                          color: _isActive ? MColors.incomeGreen : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: MSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isActive
                                  ? 'Active subscription'
                                  : 'Paused subscription',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isActive
                                  ? 'Included in commitments and reminders'
                                  : 'Paused: will not alert or log transactions',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? MColors.darkInkSecondary
                                    : MColors.lightInkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _isActive,
                        onChanged: (val) {
                          HapticFeedback.lightImpact();
                          setState(() => _isActive = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),

              // Note
              MTextFormField(
                controller: _noteController,
                label: 'Note (optional)',
                hintText: 'e.g. Account number, shared plan details',
                prefixIcon: Icons.edit_note_outlined,
              ),
              const SizedBox(height: MSizes.spaceBtwSections),

              // Submit Button
              MButton(
                icon: isEditing
                    ? Icons.check_circle_outline
                    : Icons.add_circle_outline,
                btnTitle: isEditing ? 'Save Changes' : 'Create Subscription',
                width: double.infinity,
                height: 50,
                onTap: _submit,
              ),
              const SizedBox(height: MSizes.spaceBtwSections),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    return Material(
      color: isSelected
          ? color.withValues(alpha: 0.15)
          : (isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected
              ? color
              : (isDark ? MColors.darkBorder : MColors.lightBorder),
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? color
                    : (isDark
                        ? MColors.darkInkPrimary
                        : MColors.lightInkPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
