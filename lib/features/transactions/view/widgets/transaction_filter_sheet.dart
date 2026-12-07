import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/widgets/account_picker_sheet.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/features/transactions/view/widgets/category_picker_sheet.dart';
import 'package:finora/features/transactions/view/widgets/transaction_filter_chips.dart';
import 'package:finora/shared/widgets/period_filter_section.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class TransactionFiltersSortSheet extends StatefulWidget {
  const TransactionFiltersSortSheet({
    super.key,
    required this.filters,
    required this.onChanged,
    required this.onTypeChanged,
    this.onClear,
  });

  final TransactionFilters filters;
  final ValueChanged<TransactionFilters> onChanged;
  final ValueChanged<TransactionType?> onTypeChanged;
  final Future<void> Function()? onClear;

  @override
  State<TransactionFiltersSortSheet> createState() =>
      _TransactionFiltersSortSheetState();
}

class _TransactionFiltersSortSheetState
    extends State<TransactionFiltersSortSheet> {
  late final TextEditingController _categoryController;
  late final TextEditingController _accountController;

  @override
  void initState() {
    super.initState();
    _categoryController = TextEditingController(
      text: widget.filters.category?.title ?? '',
    );
    _accountController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant TransactionFiltersSortSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = widget.filters.category?.title ?? '';
    if (_categoryController.text != nextText) {
      _categoryController.text = nextText;
    }
    _syncAccountText();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAccountText();
  }

  void _syncAccountText() {
    final accState = context.read<AccountBloc>().state;
    if (accState is AccountLoaded && widget.filters.accountId != null) {
      final matched = accState.accounts
          .where((a) => a.id == widget.filters.accountId)
          .firstOrNull;
      _accountController.text = matched?.name ?? '';
    } else {
      _accountController.text = '';
    }
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _openCategoryFilter() async {
    final bloc = context.read<CategoryBloc>();
    final categories = await ensureCategoriesLoaded(bloc);
    if (!mounted) return;

    final result = await showCategoryPickerSheet(
      context: context,
      categories: categories,
      selectedCategory: widget.filters.category,
      filterType: widget.filters.type,
      allowAllOption: true,
      showAddButton: false,
      showTypeBadge: false,
      title: 'Filter by category',
    );

    if (!mounted || result == null) return;

    if (result == 'all') {
      widget.onChanged(widget.filters.copyWith(clearCategory: true));
      return;
    }

    widget.onChanged(
      widget.filters.copyWith(category: result as CategoryModel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = widget.filters;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    final sectionTitleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: MSizes.formLabelSize,
        );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            MSizes.defaultSpace,
            MSizes.sm,
            MSizes.defaultSpace,
            MSizes.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: MColors.outline.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (widget.onClear != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: widget.onClear,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Reset all'),
                  ),
                )
              else
                const SizedBox(height: MSizes.md),
              Text('Type', style: sectionTitleStyle),
              const SizedBox(height: MSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: FilterOptionChip(
                      label: 'All',
                      selected: filters.type == null,
                      onTap: () => widget.onTypeChanged(null),
                    ),
                  ),
                  const SizedBox(width: MSizes.xs),
                  Expanded(
                    child: FilterOptionChip(
                      label: 'Income',
                      selected: filters.type == TransactionType.income,
                      selectedColor: Colors.green,
                      onTap: () => widget.onTypeChanged(TransactionType.income),
                    ),
                  ),
                  const SizedBox(width: MSizes.xs),
                  Expanded(
                    child: FilterOptionChip(
                      label: 'Expense',
                      selected: filters.type == TransactionType.expense,
                      selectedColor: Colors.red,
                      onTap: () =>
                          widget.onTypeChanged(TransactionType.expense),
                    ),
                  ),
                  const SizedBox(width: MSizes.xs),
                  Expanded(
                    child: FilterOptionChip(
                      label: 'Transfer',
                      selected: filters.type == TransactionType.transfer,
                      selectedColor: MColors.primary,
                      onTap: () =>
                          widget.onTypeChanged(TransactionType.transfer),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MSizes.md),
              Text('Period', style: sectionTitleStyle),
              const SizedBox(height: MSizes.sm),
              PeriodFilterSection(
                filters: filters,
                onChanged: widget.onChanged,
              ),
              const SizedBox(height: MSizes.md),
              MTextFormField(
                controller: _categoryController,
                label: 'Category',
                hintText: 'All categories',
                prefixIcon: filters.category != null
                    ? getCategoryIcon(filters.category!.iconIndex)
                    : Icons.category_outlined,
                readOnly: true,
                suffixWidget: filters.category != null
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: 'Clear category',
                        onPressed: () {
                          widget.onChanged(
                            widget.filters.copyWith(clearCategory: true),
                          );
                        },
                      )
                    : const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: Icon(Icons.chevron_right, size: 20),
                      ),
                onTap: _openCategoryFilter,
              ),
              BlocBuilder<AccountBloc, AccountState>(
                builder: (context, accountState) {
                  if (accountState is! AccountLoaded ||
                      accountState.accounts.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: MSizes.md),
                    child: MTextFormField(
                      controller: _accountController,
                      label: 'Account',
                      hintText: 'All accounts',
                      prefixIcon: Icons.account_balance_wallet_outlined,
                      readOnly: true,
                      suffixWidget: filters.accountId != null
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              tooltip: 'Clear account',
                              onPressed: () {
                                _accountController.clear();
                                widget.onChanged(
                                  filters.copyWith(clearAccountId: true),
                                );
                              },
                            )
                          : const Padding(
                              padding: EdgeInsets.only(right: 12),
                              child: Icon(Icons.chevron_right, size: 20),
                            ),
                      onTap: () async {
                        final picked = await showAccountPickerSheet(
                          context: context,
                          accounts: accountState.accounts,
                          balances: accountState.balances,
                          selectedAccountId: filters.accountId,
                          allowNoneOption: true,
                          noneLabel: 'All accounts',
                          title: 'Filter by account',
                        );
                        if (!mounted || picked == null) return;
                        if (picked == 'none') {
                          _accountController.clear();
                          widget.onChanged(
                            filters.copyWith(clearAccountId: true),
                          );
                        } else if (picked is AccountModel) {
                          _accountController.text = picked.name;
                          widget.onChanged(
                            filters.copyWith(
                              accountId: picked.id,
                              defaultAccountId: accountState.defaultAccountId,
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: MSizes.lg),
              Text('Sort by', style: sectionTitleStyle),
              const SizedBox(height: MSizes.sm),
              SortOrderSection(
                sortOrder: filters.sortOrder,
                onChanged: (order) =>
                    widget.onChanged(filters.copyWith(sortOrder: order)),
              ),
              const SizedBox(height: MSizes.lg),
            ],
          ),
        ),
      ),
    );
  }
}
