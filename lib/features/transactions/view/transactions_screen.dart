import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/shell/models/transactions_navigation_request.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/features/transactions/view/edit_transaction_screen.dart';
import 'package:finora/features/transactions/view/transaction_detail_screen.dart';
import 'package:finora/features/transactions/view/widgets/transaction_filter_chips.dart';
import 'package:finora/features/transactions/view/widgets/transaction_filter_sheet.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/empty_state.dart';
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
  bool _showSearchAndFilters = false;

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

            return TransactionFiltersSortSheet(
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

  Widget _buildQuickFilterChips(
    bool isDark,
    List<TransactionModel> transactions,
  ) {
    final isAllSelected = _filters.type == null &&
        _filters.dateFilter == TransactionDateFilter.all;
    final isExpenseSelected = _filters.type == TransactionType.expense;
    final isIncomeSelected = _filters.type == TransactionType.income;
    final isTransferSelected = _filters.type == TransactionType.transfer;

    final allCount = transactions.length;
    final expenseCount =
        transactions.where((t) => t.type == TransactionType.expense).length;
    final incomeCount =
        transactions.where((t) => t.type == TransactionType.income).length;
    final transferCount =
        transactions.where((t) => t.type == TransactionType.transfer).length;

    String chipLabel(String title, int count) =>
        count > 0 ? '$title ($count)' : title;

    return Padding(
      padding: const EdgeInsets.only(bottom: MSizes.sm),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: MSizes.defaultSpace),
        child: Row(
          children: [
            QuickFilterChip(
              label: chipLabel('All', allCount),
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
            QuickFilterChip(
              label: chipLabel('Expense', expenseCount),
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
            QuickFilterChip(
              label: chipLabel('Income', incomeCount),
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
            QuickFilterChip(
              label: chipLabel('Transfer', transferCount),
              isSelected: isTransferSelected,
              activeColor: MColors.primary,
              isDark: isDark,
              onTap: () {
                HapticFeedback.selectionClick();
                if (isTransferSelected) {
                  _updateFilters(_filters.copyWith(clearType: true));
                } else {
                  _updateFilters(
                    _filters.copyWith(type: TransactionType.transfer),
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
            tooltip: _showSearchAndFilters ? 'Hide search' : 'Show search',
            icon: Badge(
              isLabelVisible:
                  !_showSearchAndFilters && _filters.searchQuery.isNotEmpty,
              smallSize: 8,
              child: Icon(
                _showSearchAndFilters
                    ? Icons.search_off_rounded
                    : Icons.search_rounded,
              ),
            ),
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
                firstChild: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MSizes.defaultSpace,
                    MSizes.sm,
                    MSizes.defaultSpace,
                    MSizes.xs,
                  ),
                  child: MTextFormField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    label: 'Search',
                    hintText: 'Note, amount, or category',
                    prefixIcon: Icons.search,
                    suffixIcon:
                        _filters.searchQuery.isNotEmpty ? Icons.close : null,
                    onIconPressed: _filters.searchQuery.isNotEmpty
                        ? () {
                            _searchController.clear();
                            _updateFilters(
                              _filters.copyWith(searchQuery: ''),
                            );
                          }
                        : null,
                    onChanged: (value) =>
                        _updateFilters(_filters.copyWith(searchQuery: value)),
                  ),
                ),
                secondChild: const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 4),
              _buildQuickFilterChips(isDark, transactions),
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
                                  direction: DismissDirection.horizontal,
                                  background: Container(
                                    alignment: Alignment.centerLeft,
                                    margin: const EdgeInsets.only(
                                        bottom: MSizes.sm),
                                    padding:
                                        const EdgeInsets.only(left: MSizes.lg),
                                    decoration: BoxDecoration(
                                      color:
                                          MColors.primary.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: const Icon(
                                      Icons.edit_outlined,
                                      color: Colors.white,
                                    ),
                                  ),
                                  secondaryBackground: Container(
                                    alignment: Alignment.centerRight,
                                    margin: const EdgeInsets.only(
                                        bottom: MSizes.sm),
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
                                  confirmDismiss: (direction) async {
                                    if (direction ==
                                        DismissDirection.startToEnd) {
                                      MHelperFunctions.navigateToScreen(
                                        context,
                                        EditTransactionScreen(
                                          transaction: transaction,
                                        ),
                                      );
                                      return false;
                                    }
                                    return _confirmDeleteTransaction(
                                        transaction);
                                  },
                                  onDismissed: (_) {},
                                  child: Builder(
                                    builder: (context) {
                                      final isTransfer = transaction.type ==
                                          TransactionType.transfer;
                                      String titleText =
                                          transaction.category.title;
                                      if (isTransfer) {
                                        final accState =
                                            context.watch<AccountBloc>().state;
                                        if (accState is AccountLoaded) {
                                          final fromName = accState.accounts
                                              .where((a) =>
                                                  a.id ==
                                                  (transaction.accountId ??
                                                      accState
                                                          .defaultAccountId))
                                              .firstOrNull
                                              ?.name;
                                          final toName = accState.accounts
                                              .where((a) =>
                                                  a.id ==
                                                  transaction.toAccountId)
                                              .firstOrNull
                                              ?.name;
                                          titleText = (fromName != null &&
                                                  toName != null)
                                              ? '$fromName → $toName'
                                              : 'Transfer';
                                        } else {
                                          titleText = 'Transfer';
                                        }
                                      }

                                      return MTransactionTile(
                                        icon: isTransfer
                                            ? Icons.swap_horiz_rounded
                                            : getCategoryIcon(
                                                transaction.category.iconIndex),
                                        title: titleText,
                                        note: transaction.note,
                                        iconBgColor: isTransfer
                                            ? MColors.primary
                                            : Color(transaction.category.color),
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

