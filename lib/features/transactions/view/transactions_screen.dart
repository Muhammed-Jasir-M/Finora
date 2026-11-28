import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/settings/view/manage_categories_screen.dart';
import 'package:finora/features/shell/models/transactions_navigation_request.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/utils/transaction_filters.dart';
import 'package:finora/features/transactions/view/transaction_detail_screen.dart';
import 'package:finora/features/transactions/view/widgets/category_picker_sheet.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/period_filter_section.dart';
import 'package:finora/shared/widgets/text_form_field.dart';
import 'package:finora/shared/widgets/transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    this.navigationRequest,
    this.onNavigationRequestHandled,
    this.showBackButton = false,
  });

  final TransactionsNavigationRequest? navigationRequest;
  final VoidCallback? onNavigationRequestHandled;
  final bool showBackButton;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionFilters _filters = const TransactionFilters();
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  bool _showSearchAndFilters = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _applyNavigationRequest(fromInit: true);
  }

  @override
  void didUpdateWidget(TransactionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.navigationRequest != oldWidget.navigationRequest) {
      _applyNavigationRequest();
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _applyNavigationRequest({bool fromInit = false}) {
    final request = widget.navigationRequest;
    if (request == null) {
      return;
    }

    void apply() {
      _filters = request.filters;
      _searchController.text = request.filters.searchQuery;
    }

    if (fromInit) {
      apply();
    } else {
      setState(apply);
    }

    if (request.expandFilters) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _openFiltersSortSheet();
        }
      });
    }

    final onHandled = widget.onNavigationRequestHandled;
    if (onHandled != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          onHandled();
        }
      });
    }
  }

  void _updateFilters(TransactionFilters filters) {
    setState(() => _filters = filters);
  }

  void _applyTypeFilter(TransactionType? type) {
    var next = _filters.copyWith(
      type: type,
      clearType: type == null,
    );

    if (next.category != null && type != null && next.category!.type != type) {
      next = next.copyWith(clearCategory: true);
    }

    _updateFilters(next);
  }

  void _openFiltersSortSheet() {
    FocusManager.instance.primaryFocus?.unfocus();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void onFiltersChanged(TransactionFilters filters) {
              _updateFilters(filters);
              setSheetState(() {});
            }

            Future<void> onClearFilters() async {
              await _confirmClearFilters();
              if (context.mounted) {
                setSheetState(() {});
              }
            }

            return _TransactionFiltersSortSheet(
              filters: _filters,
              onChanged: onFiltersChanged,
              onTypeChanged: (type) {
                _applyTypeFilter(type);
                setSheetState(() {});
              },
              onClear: _filters.hasActiveFilters ? onClearFilters : null,
            );
          },
        );
      },
    );
  }

  bool get _hasCustomSort =>
      _filters.sortOrder != TransactionSortOrder.newestFirst;

  bool get _hasActiveFiltersOrSort =>
      _filters.hasActiveFilters || _hasCustomSort;

  Future<void> _confirmClearFilters() async {
    if (!_filters.hasActiveFilters) return;

    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Clear all filters?',
      message: 'This will reset search, type, period, and category.',
      confirmLabel: 'Clear',
      icon: Icons.filter_alt_off_outlined,
    );
    if (!confirmed || !mounted) return;

    _searchController.clear();
    _updateFilters(
      TransactionFilters(sortOrder: _filters.sortOrder),
    );
  }

  final Set<String> _pendingDismissedIds = {};

  Future<bool> _confirmDeleteTransaction(TransactionModel transaction) async {
    final confirmed = await MConfirmDialog.show(
      context: context,
      title: 'Delete transaction?',
      message: 'This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return false;
    setState(() {
      _pendingDismissedIds.add(transaction.tId);
    });
    context.read<TransactionBloc>().add(DeleteTransaction(transaction));
    return true;
  }

  Widget _buildQuickFilterChips(bool isDark) {
    final now = DateTime.now();
    final isAllSelected = _filters.type == null &&
        _filters.dateFilter == TransactionDateFilter.all;
    final isExpenseSelected = _filters.type == TransactionType.expense;
    final isIncomeSelected = _filters.type == TransactionType.income;
    final isThisMonthSelected =
        _filters.dateFilter == TransactionDateFilter.customMonth &&
            _filters.customMonth?.year == now.year &&
            _filters.customMonth?.month == now.month;

    return Padding(
      padding: const EdgeInsets.only(bottom: MSizes.sm),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: MSizes.defaultSpace),
        child: Row(
          children: [
            _QuickFilterChip(
              label: 'All',
              icon: Icons.tune_rounded,
              isSelected: isAllSelected,
              isDark: isDark,
              onTap: () {
                HapticFeedback.selectionClick();
                _updateFilters(
                  _filters.copyWith(
                    clearType: true,
                    dateFilter: TransactionDateFilter.all,
                    clearCustomMonth: true,
                    clearRange: true,
                  ),
                );
              },
            ),
            const SizedBox(width: MSizes.xs + 2),
            _QuickFilterChip(
              label: 'Expense',
              icon: Icons.arrow_upward_rounded,
              isSelected: isExpenseSelected,
              activeColor: MColors.expenseRed,
              isDark: isDark,
              onTap: () {
                HapticFeedback.selectionClick();
                if (isExpenseSelected) {
                  _updateFilters(_filters.copyWith(clearType: true));
                } else {
                  _updateFilters(
                    _filters.copyWith(type: TransactionType.expense),
                  );
                }
              },
            ),
            const SizedBox(width: MSizes.xs + 2),
            _QuickFilterChip(
              label: 'Income',
              icon: Icons.arrow_downward_rounded,
              isSelected: isIncomeSelected,
              activeColor: MColors.incomeGreen,
              isDark: isDark,
              onTap: () {
                HapticFeedback.selectionClick();
                if (isIncomeSelected) {
                  _updateFilters(_filters.copyWith(clearType: true));
                } else {
                  _updateFilters(
                    _filters.copyWith(type: TransactionType.income),
                  );
                }
              },
            ),
            const SizedBox(width: MSizes.xs + 2),
            _QuickFilterChip(
              label: 'This Month',
              icon: Icons.calendar_today_rounded,
              isSelected: isThisMonthSelected,
              isDark: isDark,
              onTap: () {
                HapticFeedback.selectionClick();
                if (isThisMonthSelected) {
                  _updateFilters(
                    _filters.copyWith(
                      dateFilter: TransactionDateFilter.all,
                      clearCustomMonth: true,
                    ),
                  );
                } else {
                  _updateFilters(
                    _filters.copyWith(
                      dateFilter: TransactionDateFilter.customMonth,
                      customMonth: DateTime(now.year, now.month),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: _filters.category != null
            ? '${_filters.category!.title} Transactions'
            : 'Transactions',
        showBackArrow: widget.showBackButton,
        actions: [
          IconButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() {
                _showSearchAndFilters = !_showSearchAndFilters;
                if (!_showSearchAndFilters) {
                  _searchFocusNode.unfocus();
                }
              });
            },
            tooltip: _showSearchAndFilters
                ? 'Hide search & filters'
                : 'Show search & filters',
            icon: Badge(
              isLabelVisible:
                  !_showSearchAndFilters && _filters.hasActiveFilters,
              smallSize: 8,
              child: Icon(
                _showSearchAndFilters
                    ? Icons.search_off_rounded
                    : Icons.search_rounded,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              MHelperFunctions.navigateToScreen(
                context,
                const ManageCategoriesScreen(),
              );
            },
            tooltip: 'Manage categories',
            icon: const Icon(Icons.category_outlined),
          ),
          IconButton(
            onPressed: _openFiltersSortSheet,
            tooltip: 'Filter & sort',
            icon: Badge(
              isLabelVisible: _hasActiveFiltersOrSort,
              smallSize: 8,
              child: const Icon(Icons.tune),
            ),
          ),
        ],
      ),
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state is TransactionError) {
            setState(() {
              _pendingDismissedIds.clear();
            });
            MHelperFunctions.showSnackBar(
              message: state.message,
              context: context,
              title: 'Error',
              bgColor: Colors.red,
              icon: Icons.error,
            );
          } else if (state is TransactionSuccess) {
            setState(() {
              _pendingDismissedIds.removeWhere(
                (id) => !state.transactions.any((t) => t.tId == id),
              );
            });
            if (state.message.contains('deleted')) {
              MHelperFunctions.showSnackBar(
                message: state.message,
                context: context,
                title: 'Success',
                bgColor: Colors.green,
                icon: Icons.check_circle,
              );
            }
          }
        },
        builder: (context, state) {
          if (state is TransactionLoading || state is TransactionInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = switch (state) {
            TransactionLoaded(:final transactions) => transactions,
            TransactionSuccess(:final transactions) => transactions,
            _ => <TransactionModel>[],
          };

          final filtered = _filters
              .apply(transactions)
              .where((t) => !_pendingDismissedIds.contains(t.tId))
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                sizeCurve: Curves.easeOutCubic,
                crossFadeState: _showSearchAndFilters
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        MSizes.defaultSpace,
                        MSizes.sm,
                        MSizes.defaultSpace,
                        MSizes.sm,
                      ),
                      child: MTextFormField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        label: 'Search',
                        hintText: 'Note, amount, or category',
                        prefixIcon: Icons.search,
                        suffixIcon: _filters.searchQuery.isNotEmpty
                            ? Icons.close
                            : null,
                        onIconPressed: _filters.searchQuery.isNotEmpty
                            ? () {
                                _searchController.clear();
                                _updateFilters(
                                  _filters.copyWith(searchQuery: ''),
                                );
                              }
                            : null,
                        onChanged: (value) => _updateFilters(
                            _filters.copyWith(searchQuery: value)),
                      ),
                    ),
                    _buildQuickFilterChips(isDark),
                  ],
                ),
                secondChild: const SizedBox(width: double.infinity),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: MColors.primary,
                  onRefresh: () async {
                    HapticFeedback.lightImpact();
                    context.read<TransactionBloc>().add(LoadTransaction());
                  },
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.45,
                              child: MEmptyState(
                                compact: true,
                                icon: transactions.isEmpty
                                    ? Icons.receipt_long_outlined
                                    : Icons.search_off_outlined,
                                title: transactions.isEmpty
                                    ? 'No transactions yet'
                                    : 'No matches found',
                                subtitle: transactions.isEmpty
                                    ? 'Tap + to record your first transaction'
                                    : 'Try changing search or filters',
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(MSizes.defaultSpace),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                          final transaction = filtered[index];
                          final showHeader = index == 0 ||
                              !MHelperFunctions.isSameDay(
                                transaction.dateTime,
                                filtered[index - 1].dateTime,
                              );

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showHeader)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    MHelperFunctions.formatDateHeader(
                                      transaction.dateTime,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                  ),
                                ),
                              Dismissible(
                                key: ValueKey(transaction.tId),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  margin:
                                      const EdgeInsets.only(bottom: MSizes.sm),
                                  padding:
                                      const EdgeInsets.only(right: MSizes.lg),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                  ),
                                ),
                                confirmDismiss: (_) =>
                                    _confirmDeleteTransaction(transaction),
                                onDismissed: (_) {},
                                child: MTransactionTile(
                                  icon: getCategoryIcon(
                                      transaction.category.iconIndex),
                                  title: transaction.category.title,
                                  note: transaction.note,
                                  iconBgColor:
                                      Color(transaction.category.color),
                                  amount: transaction.amount,
                                  time: MHelperFunctions.formatTime(
                                    transaction.dateTime,
                                  ),
                                  type: transaction.type,
                                  onTap: () {
                                    showTransactionDetailSheet(
                                      context,
                                      transaction,
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TransactionFiltersSortSheet extends StatefulWidget {
  const _TransactionFiltersSortSheet({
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
  State<_TransactionFiltersSortSheet> createState() =>
      _TransactionFiltersSortSheetState();
}

class _TransactionFiltersSortSheetState
    extends State<_TransactionFiltersSortSheet> {
  late final TextEditingController _categoryController;

  @override
  void initState() {
    super.initState();
    _categoryController = TextEditingController(
      text: widget.filters.category?.title ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _TransactionFiltersSortSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = widget.filters.category?.title ?? '';
    if (_categoryController.text != nextText) {
      _categoryController.text = nextText;
    }
  }

  @override
  void dispose() {
    _categoryController.dispose();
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter & sort',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (widget.onClear != null)
                    TextButton(
                      onPressed: widget.onClear,
                      child: const Text('Reset all'),
                    ),
                ],
              ),
              const SizedBox(height: MSizes.lg),
              Text('Type', style: sectionTitleStyle),
              const SizedBox(height: MSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: _FilterOptionChip(
                      label: 'All',
                      selected: filters.type == null,
                      onTap: () => widget.onTypeChanged(null),
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: _FilterOptionChip(
                      label: 'Income',
                      selected: filters.type == TransactionType.income,
                      selectedColor: Colors.green,
                      onTap: () => widget.onTypeChanged(TransactionType.income),
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: _FilterOptionChip(
                      label: 'Expense',
                      selected: filters.type == TransactionType.expense,
                      selectedColor: Colors.red,
                      onTap: () =>
                          widget.onTypeChanged(TransactionType.expense),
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

class _FilterOptionChip extends StatelessWidget {
  const _FilterOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final accent = selectedColor ?? Theme.of(context).colorScheme.primary;
    final isDark = MHelperFunctions.isDarkMode(context);
    final baseColor =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final unselectedBorder = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
    this.icon,
    this.activeColor,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final effectiveActiveColor = activeColor ?? MColors.primary;
    final bg = isSelected
        ? effectiveActiveColor.withValues(alpha: 0.12)
        : (isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle);
    final borderColor = isSelected
        ? effectiveActiveColor
        : (isDark ? MColors.darkBorder : MColors.lightBorder);
    final fg = isSelected
        ? effectiveActiveColor
        : (isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.2 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
