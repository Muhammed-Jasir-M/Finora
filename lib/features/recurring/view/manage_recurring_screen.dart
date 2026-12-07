import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/recurring/view/add_recurring_screen.dart';
import 'package:finora/features/recurring/widgets/recurring_tile.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/empty_state.dart';

class ManageRecurringScreen extends StatefulWidget {
  const ManageRecurringScreen({super.key});

  @override
  State<ManageRecurringScreen> createState() => _ManageRecurringScreenState();
}

class _ManageRecurringScreenState extends State<ManageRecurringScreen> {
  int _selectedFilterIndex = 0; // 0: All, 1: Active, 2: Paused

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final currencySymbol = CurrencyScope.of(context);

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Subscriptions & Bills',
        showBackArrow: true,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MSizes.defaultSpace),
          child: MButton(
            icon: Icons.add_circle_outline,
            btnTitle: 'Add subscription',
            width: double.infinity,
            height: 50,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const AddRecurringScreen(),
              );
            },
          ),
        ),
      ),
      body: BlocBuilder<RecurringBloc, RecurringState>(
        builder: (context, state) {
          if (state is RecurringLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final allItems = switch (state) {
            RecurringLoaded(:final items) => items,
            _ => <RecurringTransactionModel>[],
          };

          final activeItems = allItems.where((i) => i.isActive).toList();
          final pausedItems = allItems.where((i) => !i.isActive).toList();

          final totalMonthly = activeItems.fold(
            0.0,
            (sum, item) => sum + item.monthlyEquivalent,
          );

          // Find earliest next due among active items
          RecurringTransactionModel? nextDueItem;
          if (activeItems.isNotEmpty) {
            final sorted = [...activeItems]
              ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
            nextDueItem = sorted.first;
          }

          final filteredItems = switch (_selectedFilterIndex) {
            1 => activeItems,
            2 => pausedItems,
            _ => allItems,
          };

          return RefreshIndicator(
            color: MColors.primary,
            onRefresh: () async {
              HapticFeedback.lightImpact();
              context.read<RecurringBloc>().add(LoadRecurring());
              context.read<RecurringBloc>().add(ProcessDueRecurring());
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Top Hero Summary Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MSizes.defaultSpace,
                    MSizes.md,
                    MSizes.defaultSpace,
                    MSizes.sm,
                  ),
                  child: Column(
                    children: [
                      // Monthly Commitment Hero Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(MSizes.md),
                        decoration: BoxDecoration(
                          color: isDark ? MColors.cardDark : MColors.cardLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? MColors.darkBorder
                                : MColors.lightBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Monthly Commitment',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        color: isDark
                                            ? MColors.darkInkSecondary
                                            : MColors.lightInkSecondary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5,
                                      ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        MColors.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${activeItems.length} active',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: MColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${MoneyFormat.amount(totalMonthly, currencySymbol)} / month',
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? MColors.darkInkPrimary
                                    : MColors.lightInkPrimary,
                              ),
                            ),
                            if (nextDueItem != null) ...[
                              const Divider(height: 20),
                              Row(
                                children: [
                                  Icon(
                                    Icons.alarm_on_rounded,
                                    size: 15,
                                    color: MColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Next: ${nextDueItem.title} · ${DateFormat.MMMd().format(nextDueItem.nextDueDate)} (${MoneyFormat.amount(nextDueItem.amount, currencySymbol)})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? MColors.darkInkSecondary
                                            : MColors.lightInkSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: MSizes.md),

                      // Filter Row
                      Row(
                        children: [
                          _FilterPill(
                            label: 'All (${allItems.length})',
                            isSelected: _selectedFilterIndex == 0,
                            isDark: isDark,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedFilterIndex = 0);
                            },
                          ),
                          const SizedBox(width: MSizes.xs + 2),
                          _FilterPill(
                            label: 'Active (${activeItems.length})',
                            isSelected: _selectedFilterIndex == 1,
                            isDark: isDark,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedFilterIndex = 1);
                            },
                          ),
                          const SizedBox(width: MSizes.xs + 2),
                          _FilterPill(
                            label: 'Paused (${pausedItems.length})',
                            isSelected: _selectedFilterIndex == 2,
                            isDark: isDark,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedFilterIndex = 2);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Subscriptions List or Empty State
              if (filteredItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MEmptyState(
                    icon: Icons.event_repeat_rounded,
                    title: allItems.isEmpty
                        ? 'No subscriptions yet'
                        : 'No items in this filter',
                    subtitle: allItems.isEmpty
                        ? 'Add recurring bills, subscriptions, or salaries to track upcoming payments.'
                        : 'Try selecting another tab above.',
                    actionLabel: allItems.isEmpty ? 'Add Subscription' : null,
                    onAction: allItems.isEmpty
                        ? () {
                            HapticFeedback.lightImpact();
                            MHelperFunctions.navigateToScreen(
                              context,
                              const AddRecurringScreen(),
                            );
                          }
                        : null,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    MSizes.defaultSpace,
                    MSizes.sm,
                    MSizes.defaultSpace,
                    MSizes.defaultSpace,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filteredItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: MSizes.sm),
                          child: RecurringTile(
                            item: item,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              MHelperFunctions.navigateToScreen(
                                context,
                                AddRecurringScreen(item: item),
                              );
                            },
                            onEdit: () {
                              HapticFeedback.selectionClick();
                              MHelperFunctions.navigateToScreen(
                                context,
                                AddRecurringScreen(item: item),
                              );
                            },
                            onDelete: () async {
                              final confirmed = await MConfirmDialog.show(
                                context: context,
                                title: 'Delete subscription?',
                                message:
                                    'This will remove the recurring schedule. Past logged transactions will remain untouched.',
                                confirmLabel: 'Delete',
                                isDestructive: true,
                              );
                              if (confirmed && context.mounted) {
                                HapticFeedback.lightImpact();
                                context
                                    .read<RecurringBloc>()
                                    .add(DeleteRecurring(item.rId));
                              }
                            },
                            onToggleActive: (_) {
                              context
                                  .read<RecurringBloc>()
                                  .add(ToggleRecurringActive(item.rId));
                            },
                          ),
                        );
                      },
                      childCount: filteredItems.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? MColors.primary.withValues(alpha: 0.14)
        : (isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle);
    final borderColor = isSelected
        ? MColors.primary
        : (isDark ? MColors.darkBorder : MColors.lightBorder);
    final fg = isSelected
        ? MColors.primary
        : (isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.2 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
