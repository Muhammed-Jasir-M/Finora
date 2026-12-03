import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/shared/widgets/appbar.dart';

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key, this.existingGoal});

  final SavingsGoalModel? existingGoal;

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _targetAmountController;

  DateTime? _targetDate;
  String? _linkedAccountId;
  late int _selectedIconIndex;
  late int _selectedColor;

  bool get _isEditing => widget.existingGoal != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingGoal;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _targetAmountController = TextEditingController(
      text: existing != null ? existing.targetAmount.toStringAsFixed(0) : '',
    );
    _targetDate = existing?.targetDate;
    _linkedAccountId = existing?.linkedAccountId;
    _selectedIconIndex = existing?.iconIndex ?? 0;
    _selectedColor =
        existing?.color ?? categoryColorSwatches[4].toARGB32();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now.add(const Duration(days: 90)),
      firstDate: now,
      lastDate: DateTime(now.year + 20),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final existing = widget.existingGoal;
    final targetAmount = double.parse(_targetAmountController.text.trim());
    final goal = SavingsGoalModel(
      id: existing?.id ?? 'goal_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      targetAmount: targetAmount,
      targetDate: _targetDate,
      iconIndex: _selectedIconIndex,
      color: _selectedColor,
      linkedAccountId: _linkedAccountId,
      contributions: existing?.contributions ?? const [],
      createdAt: existing?.createdAt ?? DateTime.now(),
      isCompleted: (existing?.savedAmount ?? 0) >= targetAmount,
    );

    if (_isEditing) {
      context.read<GoalBloc>().add(UpdateGoal(goal));
    } else {
      context.read<GoalBloc>().add(AddGoal(goal));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbol = CurrencyScope.of(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          _isEditing ? 'Edit Goal' : 'New Savings Goal',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(MSizes.md),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Goal Name',
                hintText: 'e.g., Emergency Fund, New Phone, Vacation',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a goal name';
                }
                return null;
              },
            ),
            const SizedBox(height: MSizes.md),
            TextFormField(
              controller: _targetAmountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Target Amount',
                prefixText: '$symbol ',
              ),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a target amount greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: MSizes.md),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: MSizes.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
                side: BorderSide(color: borderColor),
              ),
              tileColor: surfaceColor,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(
                _targetDate == null
                    ? 'Target Date (Optional)'
                    : 'Target: ${DateFormat.yMMMd().format(_targetDate!)}',
              ),
              trailing: _targetDate != null
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _targetDate = null),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: _pickTargetDate,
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
                          .any((a) => a.id == _linkedAccountId)
                      ? _linkedAccountId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Account (Optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('None'),
                    ),
                    ...accountState.accounts.map(
                      (a) => DropdownMenuItem<String?>(
                        value: a.id,
                        child: Text(a.name),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _linkedAccountId = val),
                );
              },
            ),
            const SizedBox(height: MSizes.md),
            Text(
              'Icon',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: MSizes.sm),
            Wrap(
              spacing: MSizes.sm,
              runSpacing: MSizes.sm,
              children: List.generate(
                AccountGoalIcons.goalIcons.length,
                (index) {
                  final isSelected = _selectedIconIndex == index;
                  final accent = Color(_selectedColor);
                  return InkWell(
                    onTap: () => setState(() => _selectedIconIndex = index),
                    borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accent.withValues(alpha: 0.16)
                            : surfaceColor,
                        borderRadius:
                            BorderRadius.circular(MSizes.borderRadiusLg),
                        border: Border.all(
                          color: isSelected ? accent : borderColor,
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Icon(
                        AccountGoalIcons.goalIcons[index],
                        color: isSelected ? accent : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: MSizes.md),
            Text(
              'Accent Color',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: MSizes.sm),
            Wrap(
              spacing: MSizes.sm,
              runSpacing: MSizes.sm,
              children: categoryColorSwatches.take(12).map((swatch) {
                final colorInt = swatch.toARGB32();
                final isSelected = _selectedColor == colorInt;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = colorInt),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: isDark ? Colors.white : Colors.black,
                              width: 2.5,
                            )
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: MSizes.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing ? 'Save Changes' : 'Create Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
