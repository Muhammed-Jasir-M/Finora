import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/transactions/view/widgets/category_picker_sheet.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/math_operator_bar.dart';
import 'package:finora/shared/widgets/sheet_header.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

enum _BudgetTarget { total, category }

Future<void> showAddEditBudgetSheet(
  BuildContext context, {
  BudgetModel? budget,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<BudgetBloc>()),
          BlocProvider.value(value: context.read<CategoryBloc>()),
        ],
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: AddBudgetScreen(
            budget: budget,
            isBottomSheet: true,
          ),
        ),
      );
    },
  );
}

class AddBudgetScreen extends StatefulWidget {
  const AddBudgetScreen({
    super.key,
    this.budget,
    this.isBottomSheet = false,
  });

  final BudgetModel? budget;
  final bool isBottomSheet;

  bool get isEditing => budget != null;

  @override
  State<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends State<AddBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _categoryFieldKey = GlobalKey<FormFieldState<void>>();
  _BudgetTarget _target = _BudgetTarget.total;
  CategoryModel? _selectedCategory;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      final budget = widget.budget!;
      _amountController.text =
          budget.amountLimit == budget.amountLimit.roundToDouble()
              ? budget.amountLimit.toInt().toString()
              : budget.amountLimit.toString();
      if (budget.categoryId == null) {
        _target = _BudgetTarget.total;
      } else {
        _target = _BudgetTarget.category;
      }
    } else {
      final budgetState = context.read<BudgetBloc>().state;
      final existing = switch (budgetState) {
        BudgetLoaded(:final budgets) => budgets,
        BudgetSuccess(:final budgets) => budgets,
        _ => <BudgetModel>[],
      };
      if (existing.any((b) => b.categoryId == null)) {
        _target = _BudgetTarget.category;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  TextStyle? _sectionLabelStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: MSizes.formLabelSize,
        );
  }

  Future<void> _resolveCategoryIfEditing() async {
    if (!widget.isEditing || widget.budget!.categoryId == null) return;

    final categories =
        await ensureCategoriesLoaded(context.read<CategoryBloc>());
    if (!mounted) return;

    final match =
        categories.where((c) => c.cId == widget.budget!.categoryId).toList();
    if (match.isNotEmpty) {
      setState(() => _selectedCategory = match.first);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.isEditing && _selectedCategory == null) {
      _resolveCategoryIfEditing();
    }
  }

  Future<void> _openCategoryPicker() async {
    final categories =
        await ensureCategoriesLoaded(context.read<CategoryBloc>());
    if (!mounted) return;

    final budgetState = context.read<BudgetBloc>().state;
    final existingBudgets = switch (budgetState) {
      BudgetLoaded(:final budgets) => budgets,
      BudgetSuccess(:final budgets) => budgets,
      _ => <BudgetModel>[],
    };
    final budgetedCategoryIds = existingBudgets
        .where((b) =>
            b.categoryId != null &&
            (!widget.isEditing || b.bId != widget.budget?.bId))
        .map((b) => b.categoryId!)
        .toSet();

    final unbudgetedExpenseCategories = categories
        .where((c) =>
            c.type == TransactionType.expense &&
            !budgetedCategoryIds.contains(c.cId))
        .toList();

    if (unbudgetedExpenseCategories.isEmpty) {
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'No categories available',
        message: 'All expense categories already have a budget configured.',
        bgColor: Colors.orange,
        icon: Icons.info_outline,
      );
      return;
    }

    final result = await showCategoryPickerSheet(
      context: context,
      categories: unbudgetedExpenseCategories,
      selectedCategory: _selectedCategory,
      filterType: TransactionType.expense,
      allowAllOption: false,
      showAddButton: true,
      showTypeBadge: false,
      title: 'Budget category',
    );

    if (!mounted || result is! CategoryModel) return;
    setState(() => _selectedCategory = result);
    _categoryFieldKey.currentState?.validate();
  }

  double? _parseAmount() {
    return MathEvaluator.evaluate(_amountController.text.trim()) ??
        double.tryParse(_amountController.text.trim());
  }

  Future<void> _save() async {
    final isValid = _formKey.currentState!.validate() &&
        (_target != _BudgetTarget.category ||
            (_categoryFieldKey.currentState?.validate() ?? false));
    if (!isValid) return;

    final amount = _parseAmount();
    if (amount == null) return;

    setState(() => _isLoading = true);

    if (widget.isEditing) {
      final budget = widget.budget!
        ..amountLimit = amount
        ..categoryId =
            _target == _BudgetTarget.total ? null : _selectedCategory!.cId;
      context.read<BudgetBloc>().add(UpdateBudget(budget));
    } else {
      final budget = BudgetModel(
        bId: DateTime.now().millisecondsSinceEpoch.toString(),
        categoryId:
            _target == _BudgetTarget.total ? null : _selectedCategory!.cId,
        amountLimit: amount,
      );
      context.read<BudgetBloc>().add(AddBudget(budget));
    }

    if (!mounted) return;

    await context.read<BudgetBloc>().stream.firstWhere(
          (s) => s is BudgetSuccess || s is BudgetError,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final state = context.read<BudgetBloc>().state;
    if (state is BudgetSuccess) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetState = context.watch<BudgetBloc>().state;
    final existingBudgets = switch (budgetState) {
      BudgetLoaded(:final budgets) => budgets,
      BudgetSuccess(:final budgets) => budgets,
      _ => <BudgetModel>[],
    };

    final hasTotalBudget = existingBudgets.any(
      (b) =>
          b.categoryId == null &&
          (!widget.isEditing || b.bId != widget.budget?.bId),
    );

    final formBody = Form(
      key: _formKey,
      child: ListView(
        shrinkWrap: widget.isBottomSheet,
        physics: widget.isBottomSheet ? const ClampingScrollPhysics() : null,
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        children: [
          if (widget.isBottomSheet) ...[
            MSheetHeader(
              icon: Icons.pie_chart_outline_rounded,
              title: widget.isEditing ? 'Edit Budget' : 'Add Budget',
              subtitle: 'Set a monthly spending limit',
            ),
            const SizedBox(height: MSizes.md),
          ],
          Text('Budget for *', style: _sectionLabelStyle(context)),
          const SizedBox(height: MSizes.sm),
          Row(
            children: [
              Expanded(
                child: _TargetChip(
                  label: 'Total expenses',
                  selected: _target == _BudgetTarget.total,
                  enabled: !hasTotalBudget,
                  onTap: hasTotalBudget
                      ? null
                      : () => setState(() {
                            _target = _BudgetTarget.total;
                            _selectedCategory = null;
                            _categoryFieldKey.currentState?.validate();
                          }),
                ),
              ),
              const SizedBox(width: MSizes.sm),
              Expanded(
                child: _TargetChip(
                  label: 'Category',
                  selected: _target == _BudgetTarget.category,
                  onTap: () => setState(() => _target = _BudgetTarget.category),
                ),
              ),
            ],
          ),
          if (_target == _BudgetTarget.category) ...[
            const SizedBox(height: MSizes.md),
            FormField<void>(
              key: _categoryFieldKey,
              validator: (_) {
                if (_selectedCategory == null) {
                  return 'Choose a category for this budget';
                }
                return null;
              },
              builder: (field) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MTextFormField(
                      label: 'Category',
                      isRequired: true,
                      hintText: _selectedCategory?.title ?? 'Select category',
                      prefixIcon: Icons.category_outlined,
                      readOnly: true,
                      suffixIcon: Icons.chevron_right,
                      onTap: _openCategoryPicker,
                    ),
                    if (field.hasError) ...[
                      const SizedBox(height: MSizes.xs),
                      Padding(
                        padding: const EdgeInsets.only(left: MSizes.sm),
                        child: Text(
                          field.errorText!,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
          const SizedBox(height: MSizes.md),
          MTextFormField(
            controller: _amountController,
            label: 'Monthly limit',
            isRequired: true,
            hintText: 'e.g. 8000',
            prefixIcon: Icons.payments_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) {
              final amount = MathEvaluator.evaluate(value?.trim() ?? '') ??
                  double.tryParse(value?.trim() ?? '');
              if (amount == null || amount <= 0) {
                return 'Enter a budget limit greater than zero';
              }
              return null;
            },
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

              final isDark = MHelperFunctions.isDarkMode(context);
              final currencySymbol = CurrencyScope.of(context);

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
          const SizedBox(height: MSizes.sm),
          Text(
            'Tracks spending for the current calendar month.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.color
                      ?.withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: MSizes.xl),
          MButton(
            icon: widget.isEditing
                ? Icons.check_circle_outline
                : Icons.add_circle_outline,
            btnTitle: widget.isEditing ? 'Save budget' : 'Add budget',
            width: double.infinity,
            height: 50,
            onTap: _isLoading ? null : _save,
          ),
        ],
      ),
    );

    if (widget.isBottomSheet) {
      return SafeArea(child: formBody);
    }

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          widget.isEditing ? 'Edit Budget' : 'Add Budget',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: formBody,
    );
  }
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final isDark = MHelperFunctions.isDarkMode(context);
    final baseColor =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final unselectedBorder = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Opacity(
          opacity: enabled ? 1.0 : 0.42,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? accent.withValues(alpha: 0.15) : baseColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? accent : unselectedBorder,
                width: selected ? 1.5 : 1.0,
              ),
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected
                          ? accent
                          : (isDark
                              ? MColors.darkInkPrimary
                              : MColors.lightInkPrimary),
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
