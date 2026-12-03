import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/widgets/account_picker_sheet.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class AddContributionSheet extends StatefulWidget {
  const AddContributionSheet({
    super.key,
    required this.goal,
    this.existingContribution,
  });

  final SavingsGoalModel goal;
  final GoalContributionModel? existingContribution;

  static Future<void> show(
    BuildContext context,
    SavingsGoalModel goal, {
    GoalContributionModel? existingContribution,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddContributionSheet(
        goal: goal,
        existingContribution: existingContribution,
      ),
    );
  }

  @override
  State<AddContributionSheet> createState() => _AddContributionSheetState();
}

class _AddContributionSheetState extends State<AddContributionSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late final TextEditingController _accountController;
  late DateTime _selectedDate;
  String? _selectedAccountId;

  bool get _isEditing => widget.existingContribution != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingContribution;
    _amountController = TextEditingController(
      text: existing != null
          ? (existing.amount == existing.amount.roundToDouble()
              ? existing.amount.toInt().toString()
              : existing.amount.toStringAsFixed(2))
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _accountController = TextEditingController();
    _selectedDate = existing?.date ?? DateTime.now();
    _selectedAccountId =
        existing != null ? existing.accountId : widget.goal.linkedAccountId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accState = context.read<AccountBloc>().state;
    if (accState is AccountLoaded && _selectedAccountId != null) {
      final matched = accState.accounts
          .where((a) => a.id == _selectedAccountId)
          .firstOrNull;
      _accountController.text = matched?.name ?? '';
    } else {
      _accountController.text = '';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickAccount() async {
    final accState = context.read<AccountBloc>().state;
    if (accState is! AccountLoaded || accState.accounts.isEmpty) return;

    final result = await showAccountPickerSheet(
      context: context,
      accounts: accState.accounts,
      balances: accState.balances,
      selectedAccountId: _selectedAccountId,
      allowNoneOption: true,
      noneLabel: 'Not linked',
      title: 'Source Account',
    );
    if (!mounted || result == null) return;
    setState(() {
      if (result == 'none') {
        _selectedAccountId = null;
        _accountController.text = '';
      } else if (result is AccountModel) {
        _selectedAccountId = result.id;
        _accountController.text = result.name;
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();

    final amount = double.parse(_amountController.text.trim());
    final contribution = GoalContributionModel(
      id: widget.existingContribution?.id ??
          'gc_${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      date: _selectedDate,
      note: _noteController.text.trim(),
      accountId: _selectedAccountId,
      transactionId: widget.existingContribution?.transactionId,
    );

    if (_isEditing) {
      context.read<GoalBloc>().add(
            UpdateContribution(
              goalId: widget.goal.id,
              contribution: contribution,
            ),
          );
    } else {
      context.read<GoalBloc>().add(
            AddContribution(
              goalId: widget.goal.id,
              contribution: contribution,
            ),
          );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        MSizes.defaultSpace,
        MSizes.md,
        MSizes.defaultSpace,
        MSizes.defaultSpace + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: MSizes.md),
                decoration: BoxDecoration(
                  color: isDark ? MColors.darkBorder : MColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              _isEditing ? 'Edit Deposit' : 'Deposit to ${widget.goal.title}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (!_isEditing && widget.goal.remainingAmount > 0) ...[
              const SizedBox(height: 4),
              Text(
                '${MoneyFormat.amount(widget.goal.remainingAmount, symbol)} remaining to reach target',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: inkSecondary,
                    ),
              ),
            ],
            const SizedBox(height: MSizes.md),
            MTextFormField(
              controller: _amountController,
              label: 'Amount ($symbol)',
              isRequired: true,
              hintText: '0.00',
              prefixIcon: Icons.savings_outlined,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount greater than 0';
                }
                return null;
              },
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
                    label: 'Source Account (Optional)',
                    hintText: 'Not linked',
                    prefixIcon: Icons.account_balance_wallet_outlined,
                    readOnly: true,
                    suffixIcon: Icons.chevron_right,
                    onTap: _pickAccount,
                  ),
                );
              },
            ),
            const SizedBox(height: MSizes.md),
            MTextFormField(
              label: 'Date',
              hintText: DateFormat.yMMMd().format(_selectedDate),
              prefixIcon: Icons.calendar_today_outlined,
              readOnly: true,
              onTap: _pickDate,
            ),
            const SizedBox(height: MSizes.md),
            MTextFormField(
              controller: _noteController,
              label: 'Note (Optional)',
              hintText: 'e.g., Monthly savings',
              prefixIcon: Icons.notes_rounded,
            ),
            const SizedBox(height: MSizes.lg),
            MButton(
              icon: _isEditing
                  ? Icons.check_circle_outline
                  : Icons.add_circle_outline,
              btnTitle: _isEditing ? 'Save Deposit' : 'Add Deposit',
              width: double.infinity,
              height: 50,
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
