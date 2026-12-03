import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/widgets/account_card.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({super.key, this.existingAccount});

  final AccountModel? existingAccount;

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _initialBalanceController;
  late final TextEditingController _creditLimitController;

  late AccountType _selectedType;
  late int _selectedIconIndex;
  late Color _selectedColor;
  late bool _isDefault;

  bool get _isEditing => widget.existingAccount != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAccount;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _initialBalanceController = TextEditingController(
      text: existing != null ? existing.initialBalance.toStringAsFixed(0) : '0',
    );
    _creditLimitController = TextEditingController(
      text: existing?.creditLimit != null
          ? existing!.creditLimit!.toStringAsFixed(0)
          : '',
    );
    _selectedType = existing?.type ?? AccountType.bank;
    _selectedIconIndex = existing?.iconIndex ?? 1;
    _selectedColor =
        existing != null ? Color(existing.color) : categoryColorSwatches.first;
    _isDefault = existing?.isDefault ?? false;

    _nameController.addListener(_refresh);
    _initialBalanceController.addListener(_refresh);
    _creditLimitController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_refresh);
    _initialBalanceController.removeListener(_refresh);
    _creditLimitController.removeListener(_refresh);
    _nameController.dispose();
    _initialBalanceController.dispose();
    _creditLimitController.dispose();
    super.dispose();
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

    final name = _nameController.text.trim();
    final initialBalance =
        double.tryParse(_initialBalanceController.text.trim()) ?? 0.0;
    final creditLimitText = _creditLimitController.text.trim();
    final creditLimit =
        _selectedType == AccountType.creditCard && creditLimitText.isNotEmpty
            ? double.tryParse(creditLimitText)
            : null;

    final account = AccountModel(
      id: widget.existingAccount?.id ??
          'acc_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      type: _selectedType,
      initialBalance: initialBalance,
      color: _selectedColor.toARGB32(),
      iconIndex: _selectedIconIndex,
      isDefault: _isDefault,
      creditLimit: creditLimit,
    );

    if (_isEditing) {
      context.read<AccountBloc>().add(UpdateAccount(account));
    } else {
      context.read<AccountBloc>().add(AddAccount(account));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final surfaceColor = isDark ? MColors.cardDark : MColors.cardLight;

    final previewBalance =
        double.tryParse(_initialBalanceController.text.trim()) ?? 0.0;
    final previewLimit = _selectedType == AccountType.creditCard
        ? double.tryParse(_creditLimitController.text.trim())
        : null;
    final previewAccount = AccountModel(
      id: 'preview',
      name: _nameController.text.trim().isEmpty
          ? 'Account Name'
          : _nameController.text.trim(),
      type: _selectedType,
      initialBalance: previewBalance,
      color: _selectedColor.toARGB32(),
      iconIndex: _selectedIconIndex,
      isDefault: _isDefault,
      creditLimit: previewLimit,
    );

    final labelStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: MSizes.formLabelSize,
        );

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          _isEditing ? 'Edit Account' : 'New Account',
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
            AccountCard(
              account: previewAccount,
              balance: previewBalance,
            ),
            const SizedBox(height: MSizes.lg),
            Text('Account Type', style: labelStyle),
            const SizedBox(height: MSizes.sm),
            Wrap(
              spacing: MSizes.sm,
              runSpacing: MSizes.sm,
              children: AccountType.values.map((type) {
                final selected = _selectedType == type;
                return ChoiceChip(
                  label: Text(type.label),
                  selected: selected,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedType = type;
                      if (!_isEditing) {
                        _selectedIconIndex = type.index;
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: MSizes.md),
            MTextFormField(
              controller: _nameController,
              label: 'Account Name',
              isRequired: true,
              hintText: 'e.g., SBI Savings, Federal Bank, Cash',
              prefixIcon: Icons.account_balance_wallet_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an account name';
                }
                return null;
              },
            ),
            const SizedBox(height: MSizes.md),
            MTextFormField(
              controller: _initialBalanceController,
              label: 'Opening Balance ($symbol)',
              hintText: '0',
              prefixIcon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                if (double.tryParse(value.trim()) == null) {
                  return 'Enter a valid number';
                }
                return null;
              },
            ),
            if (_selectedType == AccountType.creditCard) ...[
              const SizedBox(height: MSizes.md),
              MTextFormField(
                controller: _creditLimitController,
                label: 'Credit Limit ($symbol)',
                hintText: 'Optional',
                prefixIcon: Icons.credit_card_outlined,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a positive credit limit';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: MSizes.md),
            Text('Icon', style: labelStyle),
            const SizedBox(height: MSizes.sm),
            Wrap(
              spacing: MSizes.sm,
              runSpacing: MSizes.sm,
              children: List.generate(
                AccountGoalIcons.accountIcons.length,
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
                          AccountGoalIcons.accountIcons[index],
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
            const SizedBox(height: MSizes.md),
            Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
                side: BorderSide(color: borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                title: const Text('Default Account'),
                subtitle: const Text(
                  'Pre-selected for new transactions and legacy entries',
                ),
                value: _isDefault,
                onChanged: (value) {
                  if (_isEditing &&
                      widget.existingAccount!.isDefault &&
                      !value) {
                    MHelperFunctions.showErrorSnackBar(
                      context,
                      title: 'Default Required',
                      message:
                          'Choose another account as default to switch it.',
                    );
                    return;
                  }
                  setState(() => _isDefault = value);
                },
              ),
            ),
            const SizedBox(height: MSizes.lg),
            MButton(
              icon: _isEditing
                  ? Icons.check_circle_outline
                  : Icons.add_circle_outline,
              btnTitle: _isEditing ? 'Save Changes' : 'Create Account',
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
