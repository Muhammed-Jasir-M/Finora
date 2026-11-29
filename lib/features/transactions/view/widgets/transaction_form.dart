import 'package:flutter/material.dart';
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
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/widgets/category_picker_sheet.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/receipt_attachment_field.dart';
import 'package:finora/shared/widgets/text_form_field.dart';
import 'package:image_picker/image_picker.dart';

class MTransactionForm extends StatefulWidget {
  const MTransactionForm({
    super.key,
    this.transaction,
    required this.isEditing,
    this.initialType,
  });

  final TransactionModel? transaction;
  final bool isEditing;
  final TransactionType? initialType;

  @override
  State<MTransactionForm> createState() => _MTransactionFormState();
}

class _MTransactionFormState extends State<MTransactionForm> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _transactionType = TransactionType.income;
  CategoryModel _selectedCategory = CategoryModel.empty();
  DateTime _selectedDateTime = DateTime.now();

  final _receiptStorage = ReceiptStorage();
  String? _pendingReceiptPath;
  String? _existingReceiptPath;
  bool _receiptRemoved = false;

  bool _isRecurring = false;
  RecurrenceFrequency _recurrenceFrequency = RecurrenceFrequency.monthly;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(LoadCategories());
    context.read<BudgetBloc>().add(LoadBudgets());
    _amountController.addListener(_onAmountChanged);

    if (widget.initialType != null) {
      _transactionType = widget.initialType!;
    }

    if (widget.isEditing && widget.transaction != null) {
      final transaction = widget.transaction!;

      _selectedCategory = transaction.category;
      _categoryController.text = transaction.category.title;
      _amountController.text = transaction.amount.toString();
      _noteController.text = transaction.note;
      _selectedDateTime = transaction.dateTime;
      _transactionType = transaction.type;
      _existingReceiptPath =
          transaction.receiptPath.isNotEmpty ? transaction.receiptPath : null;
    }
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _amountController.dispose();
    _categoryController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    if (mounted) setState(() {});
  }

  Widget? _buildSpendingGuard(String currencySymbol, bool isDark) {
    if (_transactionType != TransactionType.expense) return null;

    final enteredAmount =
        MathEvaluator.evaluate(_amountController.text.trim()) ??
            double.tryParse(_amountController.text.trim()) ??
            0.0;
    if (enteredAmount <= 0) return null;

    final now = DateTime.now();
    if (_selectedDateTime.year != now.year ||
        _selectedDateTime.month != now.month) {
      return null;
    }

    final budgetState = context.watch<BudgetBloc>().state;
    if (budgetState is! BudgetLoaded || budgetState.budgets.isEmpty) {
      return null;
    }

    final transactionState = context.watch<TransactionBloc>().state;
    final transactions = transactionState is TransactionLoaded
        ? transactionState.transactions
        : <TransactionModel>[];

    final currentMonthExpenses = transactions.where((t) {
      if (t.type != TransactionType.expense) return false;
      if (widget.isEditing &&
          widget.transaction != null &&
          t.tId == widget.transaction!.tId) {
        return false;
      }
      return t.dateTime.year == now.year && t.dateTime.month == now.month;
    }).toList();

    BudgetModel? matchedBudget;
    String budgetTitle = '';
    double currentSpent = 0.0;

    if (_selectedCategory != CategoryModel.empty()) {
      for (final b in budgetState.budgets) {
        if (b.categoryId == _selectedCategory.cId) {
          matchedBudget = b;
          budgetTitle = _selectedCategory.title;
          currentSpent = currentMonthExpenses
              .where((t) => t.category.cId == _selectedCategory.cId)
              .fold(0.0, (sum, t) => sum + t.amount);
          break;
        }
      }
    }

    if (matchedBudget == null) {
      for (final b in budgetState.budgets) {
        if (b.categoryId == null) {
          matchedBudget = b;
          budgetTitle = 'Total expenses';
          currentSpent = currentMonthExpenses.fold(
            0.0,
            (sum, t) => sum + t.amount,
          );
          break;
        }
      }
    }

    if (matchedBudget == null || matchedBudget.amountLimit <= 0) {
      return null;
    }

    final limit = matchedBudget.amountLimit;
    final projectedSpent = currentSpent + enteredAmount;

    if (projectedSpent > limit) {
      final overBy = projectedSpent - limit;
      return _SpendingGuardBanner(
        isOverLimit: true,
        isDark: isDark,
        message:
            'This will exceed your $budgetTitle budget for this month by ${MoneyFormat.amount(overBy, currencySymbol, decimals: 0)}.',
      );
    } else if (projectedSpent >= limit * 0.8) {
      final percent = (projectedSpent / limit * 100).toInt();
      final remaining = limit - projectedSpent;
      return _SpendingGuardBanner(
        isOverLimit: false,
        isDark: isDark,
        message:
            'This will use $percent% of your $budgetTitle budget (${MoneyFormat.amount(remaining, currencySymbol, decimals: 0)} remaining).',
      );
    }

    return null;
  }

  Future<void> _openCategoryPicker() async {
    final bloc = context.read<CategoryBloc>();
    final categories = await ensureCategoriesLoaded(bloc);
    if (!mounted) return;

    final result = await showCategoryPickerSheet(
      context: context,
      categories: categories,
      selectedCategory:
          _selectedCategory == CategoryModel.empty() ? null : _selectedCategory,
      filterType: _transactionType,
    );

    if (!mounted) return;

    if (result is CategoryModel) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedCategory = result;
        _categoryController.text = result.title;
      });
      _formKey.currentState?.validate();
    } else if (result == null) {
      context.read<CategoryBloc>().add(LoadCategories());
    }
  }

  void _setTransactionType(TransactionType type) {
    if (_transactionType != type) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _transactionType = type;
      if (_selectedCategory != CategoryModel.empty() &&
          _selectedCategory.type != type) {
        _selectedCategory = CategoryModel.empty();
        _categoryController.clear();
      }
    });
  }

  String? get _receiptPreviewPath {
    if (_receiptRemoved) return null;
    return _pendingReceiptPath ?? _existingReceiptPath;
  }

  Future<void> _pickReceipt(ImageSource source) async {
    final path = await pickReceiptImage(source);
    if (!mounted || path == null) return;
    setState(() {
      _pendingReceiptPath = path;
      _receiptRemoved = false;
    });
  }

  void _removeReceipt() {
    setState(() {
      _pendingReceiptPath = null;
      _receiptRemoved = true;
    });
  }

  Future<String> _resolveReceiptPath(String transactionId) async {
    if (_receiptRemoved) {
      await _receiptStorage.deleteForTransaction(transactionId);
      return '';
    }

    if (_pendingReceiptPath != null) {
      final saved = await _receiptStorage.saveFromPath(
        transactionId,
        _pendingReceiptPath!,
      );
      return saved ?? '';
    }

    return _existingReceiptPath ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final isEditing = widget.isEditing;
    final currencySymbol = CurrencyScope.of(context);
    final spendingGuard = _buildSpendingGuard(currencySymbol, isDark);

    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionLoading) {
          setState(() => isLoading = true);
        } else if (state is TransactionSuccess) {
          setState(() => isLoading = false);
          Navigator.pop(context);
        } else if (state is TransactionError) {
          setState(() => isLoading = false);
          MHelperFunctions.showSnackBar(
            message: state.message,
            context: context,
            title: 'Error',
            bgColor: Colors.red,
            icon: Icons.error,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Type *',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: MSizes.formLabelSize,
                    ),
              ),
              const SizedBox(height: MSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: _TypeChip(
                      label: 'Income',
                      isSelected: _transactionType == TransactionType.income,
                      color: Colors.green,
                      onTap: () => _setTransactionType(TransactionType.income),
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: _TypeChip(
                      label: 'Expense',
                      isSelected: _transactionType == TransactionType.expense,
                      color: Colors.red,
                      onTap: () => _setTransactionType(TransactionType.expense),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              Text(
                'Amount *',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: MSizes.formLabelSize,
                    ),
              ),
              const SizedBox(height: MSizes.sm),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  final evaluated =
                      MathEvaluator.evaluate(value?.trim() ?? '') ??
                          double.tryParse(value?.trim() ?? '');
                  if (evaluated == null || evaluated <= 0) {
                    return 'Enter a valid amount greater than zero';
                  }
                  return null;
                },
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 4),
                    child: Align(
                      alignment: Alignment.center,
                      widthFactor: 1,
                      child: Text(
                        currencySymbol,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                      ),
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDark ? MColors.dark : MColors.light,
                  contentPadding: const EdgeInsets.symmetric(vertical: 20),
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
              MathOperatorBar(
                controller: _amountController,
                onEvaluated: (_) => _onAmountChanged(),
              ),
              if (spendingGuard != null) ...[
                spendingGuard,
              ],
              const SizedBox(height: MSizes.spaceBtwItems),
              MTextFormField(
                controller: _categoryController,
                label: 'Category',
                isRequired: true,
                hintText: 'Tap to select',
                readOnly: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (_) {
                  if (_selectedCategory == CategoryModel.empty() ||
                      _categoryController.text.trim().isEmpty) {
                    return 'Please select a category';
                  }
                  return null;
                },
                prefixIcon: _selectedCategory != CategoryModel.empty()
                    ? getCategoryIcon(_selectedCategory.iconIndex)
                    : FontAwesomeIcons.list,
                suffixIcon: Icons.chevron_right,
                onTap: _openCategoryPicker,
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              MTextFormField(
                label: 'Date',
                isRequired: true,
                hintText: DateFormat('dd/MM/yyyy').format(_selectedDateTime),
                prefixIcon: FontAwesomeIcons.calendar,
                readOnly: true,
                onTap: () async {
                  final pickerDate = await showDatePicker(
                    context: context,
                    initialDate: _selectedDateTime,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );

                  if (pickerDate != null) {
                    setState(() {
                      _selectedDateTime = DateTime(
                        pickerDate.year,
                        pickerDate.month,
                        pickerDate.day,
                        _selectedDateTime.hour,
                        _selectedDateTime.minute,
                      );
                    });
                  }
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              MTextFormField(
                label: 'Time',
                hintText: DateFormat('hh:mm a').format(_selectedDateTime),
                prefixIcon: FontAwesomeIcons.clock,
                readOnly: true,
                onTap: () async {
                  final pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
                  );

                  if (pickedTime != null) {
                    setState(() {
                      _selectedDateTime = DateTime(
                        _selectedDateTime.year,
                        _selectedDateTime.month,
                        _selectedDateTime.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                    });
                  }
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              MTextFormField(
                controller: _noteController,
                label: 'Note',
                hintText: 'Add details about this transaction',
                prefixIcon: FontAwesomeIcons.noteSticky,
                maxLines: 4,
                minLines: 2,
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              ReceiptAttachmentField(
                previewPath: _receiptPreviewPath,
                onPickGallery: () => _pickReceipt(ImageSource.gallery),
                onPickCamera: () => _pickReceipt(ImageSource.camera),
                onRemove: _removeReceipt,
              ),
              if (!isEditing) ...[
                const SizedBox(height: MSizes.spaceBtwItems),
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
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: MColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.event_repeat_rounded,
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
                                    'Repeat transaction',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Track as recurring bill or subscription',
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
                              value: _isRecurring,
                              onChanged: (val) {
                                HapticFeedback.lightImpact();
                                setState(() => _isRecurring = val);
                              },
                            ),
                          ],
                        ),
                        if (_isRecurring) ...[
                          const Divider(height: 16),
                          Row(
                            children: RecurrenceFrequency.values.map((freq) {
                              final isSelected = _recurrenceFrequency == freq;
                              return Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  child: Material(
                                    color: isSelected
                                        ? MColors.primary
                                            .withValues(alpha: 0.18)
                                        : Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                        color: isSelected
                                            ? MColors.primary
                                            : (isDark
                                                ? MColors.darkBorder
                                                : MColors.lightBorder),
                                      ),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(
                                            () => _recurrenceFrequency = freq);
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        child: Center(
                                          child: Text(
                                            freq.label,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? MColors.primary
                                                  : null,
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
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: MSizes.spaceBtwSections),
              Center(
                child: MButton(
                  icon: isEditing
                      ? Icons.check_circle_outline
                      : Icons.add_circle_outline,
                  btnTitle: isLoading
                      ? isEditing
                          ? 'Updating...'
                          : 'Creating...'
                      : isEditing
                          ? 'Update Transaction'
                          : 'Create Transaction',
                  width: double.infinity,
                  height: 50,
                  onTap: isLoading ? null : _validateAndSubmitTask,
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwSections),
            ],
          ),
        ),
      ),
    );
  }

  void _validateAndSubmitTask() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    HapticFeedback.lightImpact();

    final amount = MathEvaluator.evaluate(_amountController.text.trim()) ??
        double.parse(_amountController.text.trim());
    final bloc = context.read<TransactionBloc>();

    if (widget.isEditing && widget.transaction != null) {
      final receiptPath = await _resolveReceiptPath(widget.transaction!.tId);
      if (!mounted) return;

      widget.transaction!
        ..category = _selectedCategory
        ..amount = amount
        ..dateTime = _selectedDateTime
        ..type = _transactionType
        ..note = _noteController.text.trim()
        ..receiptPath = receiptPath;
      bloc.add(UpdateTransaction(widget.transaction!));
    } else {
      final transactionId = DateTime.now().millisecondsSinceEpoch.toString();
      final receiptPath = await _resolveReceiptPath(transactionId);
      if (!mounted) return;

      bloc.add(
        AddTransaction(
          TransactionModel(
            tId: transactionId,
            category: _selectedCategory,
            amount: amount,
            dateTime: _selectedDateTime,
            type: _transactionType,
            note: _noteController.text.trim(),
            receiptPath: receiptPath,
          ),
        ),
      );

      if (_isRecurring) {
        final recurringBloc = context.read<RecurringBloc>();
        final nextDate = recurringBloc.repository
            .calculateNextDueDate(_selectedDateTime, _recurrenceFrequency);
        final recItem = RecurringTransactionModel(
          rId: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _selectedCategory.title,
          amount: amount,
          type: _transactionType,
          category: _selectedCategory,
          frequency: _recurrenceFrequency,
          startDate: _selectedDateTime,
          nextDueDate: nextDate,
          lastLoggedDate: _selectedDateTime,
          autoLog: false,
          isActive: true,
          note: _noteController.text.trim(),
        );
        recurringBloc.add(AddRecurring(recItem));
      }
    }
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
    final baseColor =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final unselectedBorder = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : baseColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : unselectedBorder,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isSelected
                        ? color
                        : (isDark
                            ? MColors.darkInkPrimary
                            : MColors.lightInkPrimary),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpendingGuardBanner extends StatelessWidget {
  const _SpendingGuardBanner({
    required this.isOverLimit,
    required this.isDark,
    required this.message,
  });

  final bool isOverLimit;
  final bool isDark;
  final String message;

  @override
  Widget build(BuildContext context) {
    final borderColor = isOverLimit ? MColors.expenseRed : MColors.secondary;
    final bgColor = borderColor.withValues(alpha: isDark ? 0.12 : 0.08);
    final icon =
        isOverLimit ? Icons.warning_amber_rounded : Icons.info_outline_rounded;
    final textColor = isOverLimit
        ? (isDark ? const Color(0xFFFF8A80) : MColors.expenseRed)
        : (isDark ? const Color(0xFFFFD54F) : MColors.secondary);

    return Container(
      margin: const EdgeInsets.only(top: MSizes.sm),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.5),
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: borderColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: textColor,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
