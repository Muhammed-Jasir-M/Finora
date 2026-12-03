import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';

class AddContributionSheet extends StatefulWidget {
  const AddContributionSheet({super.key, required this.goal});

  final SavingsGoalModel goal;

  static Future<void> show(BuildContext context, SavingsGoalModel goal) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MSizes.borderRadiusXl),
        ),
      ),
      builder: (_) => AddContributionSheet(goal: goal),
    );
  }

  @override
  State<AddContributionSheet> createState() => _AddContributionSheetState();
}

class _AddContributionSheetState extends State<AddContributionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedAccountId;

  @override
  void initState() {
    super.initState();
    _selectedAccountId = widget.goal.linkedAccountId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountController.text.trim());
    final contribution = GoalContributionModel(
      id: 'gc_${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      date: DateTime.now(),
      note: _noteController.text.trim(),
      accountId: _selectedAccountId,
    );

    context.read<GoalBloc>().add(
          AddContribution(
            goalId: widget.goal.id,
            contribution: contribution,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final symbol = CurrencyScope.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        MSizes.md,
        MSizes.md,
        MSizes.md,
        MSizes.md + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deposit to ${widget.goal.title}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: MSizes.md),
            TextFormField(
              controller: _amountController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '$symbol ',
              ),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: MSizes.md),
            BlocBuilder<AccountBloc, AccountState>(
              builder: (context, accountState) {
                if (accountState is! AccountLoaded ||
                    accountState.accounts.isEmpty) {
                  return const SizedBox.shrink();
                }
                return DropdownButtonFormField<String?>(
                  initialValue: accountState.accounts
                          .any((a) => a.id == _selectedAccountId)
                      ? _selectedAccountId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Source Account (Optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Not linked'),
                    ),
                    ...accountState.accounts.map(
                      (a) => DropdownMenuItem<String?>(
                        value: a.id,
                        child: Text(a.name),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedAccountId = val),
                );
              },
            ),
            const SizedBox(height: MSizes.md),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (Optional)',
                hintText: 'e.g., Monthly savings',
              ),
            ),
            const SizedBox(height: MSizes.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Add Deposit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
