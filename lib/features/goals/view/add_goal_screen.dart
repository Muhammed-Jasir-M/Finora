import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/widgets/account_picker_sheet.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/goals/view/widgets/goal_card.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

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
  late final TextEditingController _accountController;

  DateTime? _targetDate;
  String? _linkedAccountId;
  late int _selectedIconIndex;
  late Color _selectedColor;

  bool get _isEditing => widget.existingGoal != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingGoal;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _targetAmountController = TextEditingController(
      text: existing != null ? existing.targetAmount.toStringAsFixed(0) : '',
    );
    _accountController = TextEditingController();
    _targetDate = existing?.targetDate;
    _linkedAccountId = existing?.linkedAccountId;
    _selectedIconIndex = existing?.iconIndex ?? 0;
    _selectedColor = existing != null
        ? Color(existing.color)
        : categoryColorSwatches[4];

    _titleController.addListener(_refresh);
    _targetAmountController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAccountText();
  }

  void _syncAccountText() {
    final accState = context.read<AccountBloc>().state;
    if (accState is AccountLoaded && _linkedAccountId != null) {
      final matched =
          accState.accounts.where((a) => a.id == _linkedAccountId).firstOrNull;
      _accountController.text = matched?.name ?? '';
    } else {
      _accountController.text = '';
    }
  }

  @override
  void dispose() {
    _titleController.removeListener(_refresh);
    _targetAmountController.removeListener(_refresh);
    _titleController.dispose();
    _targetAmountController.dispose();
    _accountController.dispose();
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

  Future<void> _pickAccount() async {
    final accState = context.read<AccountBloc>().state;
    if (accState is! AccountLoaded || accState.accounts.isEmpty) return;

    final result = await showAccountPickerSheet(
      context: context,
      accounts: accState.accounts,
      balances: accState.balances,
      selectedAccountId: _linkedAccountId,
      allowNoneOption: true,
      noneLabel: 'No preferred account',
      title: 'Preferred Account',
    );
    if (!mounted || result == null) return;
    setState(() {
      if (result == 'none') {
        _linkedAccountId = null;
        _accountController.text = '';
      } else if (result is AccountModel) {
        _linkedAccountId = result.id;
        _accountController.text = result.name;
      }
    });
  }

  Future<void> _openCustomColorPicker() async {
    final isDark = MHelperFunctions.isDarkMode(context);
    final sheetBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        Color tempColor = _selectedColor;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Material(
              color: sheetBg,
              shape: RoundedRectangleBorder(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                side: BorderSide(color: borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Custom Color',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 16),
                    ColorPicker(
                      pickerColor: tempColor,
                      onColorChanged: (value) {
                        setSheetState(() => tempColor = value);
                        setState(() => _selectedColor = value);
                      },
                      enableAlpha: false,
                      displayThumbColor: true,
                      paletteType: PaletteType.hsvWithHue,
                    ),
                    const SizedBox(height: 20),
                    MButton(
                      btnTitle: 'Select Color',
                      width: double.infinity,
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();

    final existing = widget.existingGoal;
    final targetAmount = double.parse(_targetAmountController.text.trim());
    final goal = SavingsGoalModel(
      id: existing?.id ?? 'goal_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      targetAmount: targetAmount,
      targetDate: _targetDate,
      iconIndex: _selectedIconIndex,
      color: _selectedColor.toARGB32(),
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
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;

    final previewTarget =
        double.tryParse(_targetAmountController.text.trim()) ?? 10000;
    final previewGoal = SavingsGoalModel(
      id: 'preview',
      title: _titleController.text.trim().isEmpty
          ? 'Savings Goal'
          : _titleController.text.trim(),
      targetAmount: previewTarget > 0 ? previewTarget : 10000,
      targetDate: _targetDate,
      iconIndex: _selectedIconIndex,
      color: _selectedColor.toARGB32(),
      contributions: widget.existingGoal?.contributions ?? const [],
      createdAt: DateTime.now(),
    );

    final labelStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: MSizes.formLabelSize,
        );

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
          padding: const EdgeInsets.all(MSizes.defaultSpace),
          children: [
            GoalCard(goal: previewGoal),
            const SizedBox(height: MSizes.md),
            MTextFormField(
              controller: _titleController,
              label: 'Goal Name',
              isRequired: true,
              hintText: 'e.g., Emergency Fund, New Phone, Vacation',
              prefixIcon: Icons.flag_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a goal name';
                }
                return null;
              },
            ),
            const SizedBox(height: MSizes.sm + 4),
            MTextFormField(
              controller: _targetAmountController,
              label: 'Target Amount ($symbol)',
              isRequired: true,
              hintText: '0.00',
              prefixIcon: Icons.savings_outlined,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a target amount greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: MSizes.sm + 4),
            Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
                side: BorderSide(color: borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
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
            ),
            BlocBuilder<AccountBloc, AccountState>(
              builder: (context, accountState) {
                if (accountState is! AccountLoaded ||
                    accountState.accounts.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: MSizes.sm + 4),
                  child: MTextFormField(
                    controller: _accountController,
                    label: 'Preferred Account',
                    hintText: 'No preferred account',
                    prefixIcon: Icons.account_balance_wallet_outlined,
                    readOnly: true,
                    suffixIcon: Icons.chevron_right,
                    onTap: _pickAccount,
                  ),
                );
              },
            ),
            const SizedBox(height: MSizes.md),
            Text('Icon', style: labelStyle),
            const SizedBox(height: MSizes.sm),
            Wrap(
              spacing: MSizes.sm,
              runSpacing: MSizes.sm,
              children: List.generate(
                AccountGoalIcons.goalIcons.length,
                (index) {
                  final isSelected = _selectedIconIndex == index;
                  return Material(
                    color: isSelected
                        ? _selectedColor.withValues(alpha: 0.16)
                        : surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(MSizes.borderRadiusLg),
                      side: BorderSide(
                        color: isSelected ? _selectedColor : borderColor,
                        width: isSelected ? 1.8 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _selectedIconIndex = index),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          AccountGoalIcons.goalIcon(index),
                          color: isSelected ? _selectedColor : null,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: MSizes.md),
            Text('Accent Color', style: labelStyle),
            const SizedBox(height: MSizes.sm),
            Wrap(
              spacing: MSizes.sm,
              runSpacing: MSizes.sm,
              children: [
                ...categoryColorSwatches.take(11).map((swatch) {
                  final isSelected =
                      _selectedColor.toARGB32() == swatch.toARGB32();
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = swatch),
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
                          ? const Icon(Icons.check,
                              size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }),
                GestureDetector(
                  onTap: _openCustomColorPicker,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: const Icon(Icons.colorize_rounded, size: 17),
                  ),
                ),
              ],
            ),
            const SizedBox(height: MSizes.lg),
            MButton(
              icon: _isEditing
                  ? Icons.check_circle_outline
                  : Icons.add_circle_outline,
              btnTitle: _isEditing ? 'Save Changes' : 'Create Goal',
              width: double.infinity,
              height: 50,
              onTap: _submit,
            ),
            const SizedBox(height: MSizes.md),
          ],
        ),
      ),
    );
  }
}
