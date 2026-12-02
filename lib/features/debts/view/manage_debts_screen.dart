import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/debts/view/add_debt_screen.dart';
import 'package:finora/features/debts/widgets/debt_card.dart';
import 'package:finora/features/debts/widgets/debt_summary_header.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';

enum _DebtFilterTab { all, lent, borrowed, settled }

class ManageDebtsScreen extends StatefulWidget {
  const ManageDebtsScreen({super.key});

  @override
  State<ManageDebtsScreen> createState() => _ManageDebtsScreenState();
}

class _ManageDebtsScreenState extends State<ManageDebtsScreen> {
  _DebtFilterTab _activeTab = _DebtFilterTab.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          'Debts & Borrowing',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'finoraDebtsFab',
        onPressed: () {
          MHelperFunctions.navigateToScreen(
            context,
            const AddDebtScreen(),
          );
        },
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text(
          'Add Debt',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: BlocConsumer<DebtBloc, DebtState>(
        listener: (context, state) {
          if (state is DebtError) {
            MHelperFunctions.showSnackBar(
              message: state.message,
              context: context,
              title: 'Error',
              bgColor: Colors.red,
              icon: Icons.error,
            );
          } else if (state is DebtSuccess) {
            MHelperFunctions.showSnackBar(
              message: state.message,
              context: context,
              title: 'Success',
              bgColor: Colors.green,
              icon: Icons.check_circle,
            );
          }
        },
        builder: (context, state) {
          if (state is DebtLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final debts = state is DebtLoaded
              ? state.debts
              : (state is DebtSuccess ? state.debts : <DebtModel>[]);
          final summary = state is DebtLoaded
              ? state.summary
              : (state is DebtSuccess ? state.summary : null);

          final filteredDebts = switch (_activeTab) {
            _DebtFilterTab.all => debts
                .where((d) => !d.isSettled && d.remainingAmount > 0)
                .toList(),
            _DebtFilterTab.lent => debts
                .where((d) =>
                    d.type == DebtType.lent &&
                    !d.isSettled &&
                    d.remainingAmount > 0)
                .toList(),
            _DebtFilterTab.borrowed => debts
                .where((d) =>
                    d.type == DebtType.borrowed &&
                    !d.isSettled &&
                    d.remainingAmount > 0)
                .toList(),
            _DebtFilterTab.settled => debts
                .where((d) => d.isSettled || d.remainingAmount <= 0)
                .toList(),
          };

          return RefreshIndicator(
            onRefresh: () async {
              context.read<DebtBloc>().add(LoadDebts());
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                MSizes.defaultSpace,
                MSizes.sm,
                MSizes.defaultSpace,
                80, // room for floating button
              ),
              children: [
                if (summary != null) ...[
                  DebtSummaryHeader(summary: summary),
                  const SizedBox(height: MSizes.spaceBtwItems),
                ],
                // Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterTabChip(
                        label:
                            'Active (${debts.where((d) => !d.isSettled && d.remainingAmount > 0).length})',
                        isSelected: _activeTab == _DebtFilterTab.all,
                        onTap: () =>
                            setState(() => _activeTab = _DebtFilterTab.all),
                      ),
                      const SizedBox(width: MSizes.sm),
                      _FilterTabChip(
                        label:
                            'Owed to Me (${debts.where((d) => d.type == DebtType.lent && !d.isSettled && d.remainingAmount > 0).length})',
                        isSelected: _activeTab == _DebtFilterTab.lent,
                        onTap: () =>
                            setState(() => _activeTab = _DebtFilterTab.lent),
                      ),
                      const SizedBox(width: MSizes.sm),
                      _FilterTabChip(
                        label:
                            'I Owe (${debts.where((d) => d.type == DebtType.borrowed && !d.isSettled && d.remainingAmount > 0).length})',
                        isSelected: _activeTab == _DebtFilterTab.borrowed,
                        onTap: () => setState(
                            () => _activeTab = _DebtFilterTab.borrowed),
                      ),
                      const SizedBox(width: MSizes.sm),
                      _FilterTabChip(
                        label:
                            'Settled (${debts.where((d) => d.isSettled || d.remainingAmount <= 0).length})',
                        isSelected: _activeTab == _DebtFilterTab.settled,
                        onTap: () =>
                            setState(() => _activeTab = _DebtFilterTab.settled),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: MSizes.spaceBtwItems),
                // Debts List
                if (filteredDebts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: MEmptyState(
                      icon: Icons.people_outline_rounded,
                      title: _emptyTitleForTab(_activeTab),
                      subtitle: _emptySubtitleForTab(_activeTab),
                      actionLabel: _activeTab != _DebtFilterTab.settled
                          ? 'Add debt'
                          : null,
                      onAction: _activeTab != _DebtFilterTab.settled
                          ? () {
                              MHelperFunctions.navigateToScreen(
                                context,
                                const AddDebtScreen(),
                              );
                            }
                          : null,
                    ),
                  )
                else
                  ...filteredDebts.map((debt) => DebtCard(debt: debt)),
              ],
            ),
          );
        },
      ),
    );
  }

  String _emptyTitleForTab(_DebtFilterTab tab) {
    return switch (tab) {
      _DebtFilterTab.all => 'No active debts',
      _DebtFilterTab.lent => 'Nobody owes you money',
      _DebtFilterTab.borrowed => 'You do not owe anyone money',
      _DebtFilterTab.settled => 'No settled debts yet',
    };
  }

  String _emptySubtitleForTab(_DebtFilterTab tab) {
    return switch (tab) {
      _DebtFilterTab.all =>
        'Track informal loans with friends, family, or colleagues',
      _DebtFilterTab.lent =>
        'When you lend money or split a bill, track it here',
      _DebtFilterTab.borrowed =>
        'When you borrow money from someone, track it here',
      _DebtFilterTab.settled =>
        'Fully paid loans and settlements will appear here',
    };
  }
}

class _FilterTabChip extends StatelessWidget {
  const _FilterTabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: theme.colorScheme.primary.withValues(alpha: 0.18),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? theme.colorScheme.primary : null,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
    );
  }
}
