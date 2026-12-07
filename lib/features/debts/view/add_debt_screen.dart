import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class AddDebtScreen extends StatefulWidget {
  const AddDebtScreen({super.key, this.debt});

  final DebtModel? debt;

  bool get isEditing => debt != null;

  @override
  State<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends State<AddDebtScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _personController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  DebtType _selectedType = DebtType.lent;
  DateTime _selectedDate = DateTime.now();
  DateTime? _selectedDueDate;
  bool _logTransaction = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      final d = widget.debt!;
      _personController = TextEditingController(text: d.personName);
      _amountController = TextEditingController(
        text: d.totalAmount == d.totalAmount.roundToDouble()
            ? d.totalAmount.toInt().toString()
            : d.totalAmount.toStringAsFixed(2),
      );
      _noteController = TextEditingController(text: d.note);
      _selectedType = d.type;
      _selectedDate = d.date;
      _selectedDueDate = d.dueDate;
      _logTransaction = false; // don't re-log on edit
    } else {
      _personController = TextEditingController();
      _amountController = TextEditingController();
      _noteController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _personController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final personName = _personController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final note = _noteController.text.trim();

    if (widget.isEditing) {
      final updated = widget.debt!.copyWith(
        personName: personName,
        totalAmount: amount,
        note: note,
        type: _selectedType,
        date: _selectedDate,
        dueDate: _selectedDueDate,
      );
      context.read<DebtBloc>().add(UpdateDebt(updated));
    } else {
      final newDebt = DebtModel(
        id: 'debt_${DateTime.now().millisecondsSinceEpoch}',
        personName: personName,
        type: _selectedType,
        totalAmount: amount,
        date: _selectedDate,
        dueDate: _selectedDueDate,
        note: note,
      );
      context.read<DebtBloc>().add(
            AddDebt(
              debt: newDebt,
              logTransaction: _logTransaction,
            ),
          );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);

    return Scaffold(
      appBar: MAppBar(
        showBackArrow: true,
        title: Text(
          widget.isEditing ? 'Edit Debt' : 'Add Debt / Borrowing',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Segmented type selector: I Lent vs I Borrowed
              Text(
                'Type',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: MSizes.formLabelSize,
                    ),
              ),
              const SizedBox(height: MSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: _TypeChip(
                      label: 'I Lent (Owed to me)',
                      subtitle: 'You gave money',
                      isSelected: _selectedType == DebtType.lent,
                      color: Colors.green,
                      isDark: isDark,
                      onTap: () =>
                          setState(() => _selectedType = DebtType.lent),
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: _TypeChip(
                      label: 'I Borrowed (I owe)',
                      subtitle: 'You received money',
                      isSelected: _selectedType == DebtType.borrowed,
                      color: Colors.redAccent,
                      isDark: isDark,
                      onTap: () =>
                          setState(() => _selectedType = DebtType.borrowed),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Person name
              MTextFormField(
                controller: _personController,
                textCapitalization: TextCapitalization.words,
                label: _selectedType == DebtType.lent
                    ? 'Borrower Name (Who owes you?)'
                    : 'Lender Name (Whom do you owe?)',
                hintText: 'e.g. Rahul Sharma, Mom, Office Group',
                prefixIcon: Icons.person_outline_rounded,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a person or group name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Amount field
              Text(
                'Amount',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: MSizes.formLabelSize,
                    ),
              ),
              const SizedBox(height: MSizes.sm),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount greater than zero';
                  }
                  return null;
                },
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 4),
                    child: Align(
                      alignment: Alignment.center,
                      widthFactor: 1,
                      child: Text(
                        symbol,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                      ),
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: isDark
                          ? MColors.outline.withValues(alpha: 0.20)
                          : MColors.outline.withValues(alpha: 0.35),
                    ),
                  ),
                  filled: true,
                  fillColor: isDark ? MColors.dark : MColors.light,
                  contentPadding: const EdgeInsets.symmetric(vertical: 20),
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Date recorded
              MTextFormField(
                label: 'Date',
                hintText: MHelperFunctions.formatDate(_selectedDate),
                prefixIcon: Icons.calendar_today_outlined,
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() => _selectedDate = picked);
                  }
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Due Date (optional)
              MTextFormField(
                label: 'Due Date (Optional target date)',
                hintText: _selectedDueDate != null
                    ? MHelperFunctions.formatDate(_selectedDueDate!)
                    : 'No due date set',
                prefixIcon: Icons.event_available_outlined,
                suffixIcon: _selectedDueDate != null ? Icons.close : null,
                onIconPressed: _selectedDueDate != null
                    ? () => setState(() => _selectedDueDate = null)
                    : null,
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDueDate ??
                        DateTime.now().add(const Duration(days: 14)),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) {
                    setState(() => _selectedDueDate = picked);
                  }
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Note
              MTextFormField(
                controller: _noteController,
                label: 'Note / Reason (Optional)',
                hintText: 'e.g. Dinner split, concert tickets, cash borrowed',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
                minLines: 1,
              ),
              // Toggle transaction logging (only when adding new debt)
              if (!widget.isEditing) ...[
                const SizedBox(height: MSizes.spaceBtwItems),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _logTransaction,
                  onChanged: (val) => setState(() => _logTransaction = val),
                  title: Text(
                    'Record in wallet transactions',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  subtitle: Text(
                    _selectedType == DebtType.lent
                        ? 'Logs an Expense of $symbol${_amountController.text.trim()} right now'
                        : 'Logs an Income of $symbol${_amountController.text.trim()} right now',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.color
                              ?.withValues(alpha: 0.7),
                        ),
                  ),
                ),
              ],
              const SizedBox(height: MSizes.spaceBtwSections),
              MButton(
                icon: widget.isEditing
                    ? Icons.check_circle_outline
                    : Icons.add_circle_outline,
                btnTitle: _isSubmitting
                    ? 'Saving...'
                    : (widget.isEditing ? 'Save Changes' : 'Create Debt'),
                width: double.infinity,
                height: 50,
                onTap: _isSubmitting ? null : _submit,
              ),
              const SizedBox(height: MSizes.spaceBtwSections),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final bool isSelected;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : (isDark ? MColors.dark : MColors.light),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? color
                : (isDark
                    ? MColors.outline.withValues(alpha: 0.20)
                    : MColors.outline.withValues(alpha: 0.35)),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 16,
                  color: isSelected ? color : Colors.grey,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isSelected ? color : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withValues(alpha: 0.65),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
