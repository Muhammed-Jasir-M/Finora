import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

Future<void> showRecordSettlementSheet(
  BuildContext context, {
  required DebtModel debt,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => RecordSettlementSheet(debt: debt),
  );
}

class RecordSettlementSheet extends StatefulWidget {
  const RecordSettlementSheet({
    super.key,
    required this.debt,
  });

  final DebtModel debt;

  @override
  State<RecordSettlementSheet> createState() => _RecordSettlementSheetState();
}

class _RecordSettlementSheetState extends State<RecordSettlementSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  DateTime _selectedDate = DateTime.now();
  bool _logTransaction = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final remaining = widget.debt.remainingAmount;
    final initialText = remaining == remaining.roundToDouble()
        ? remaining.toInt().toString()
        : remaining.toStringAsFixed(2);
    _amountController = TextEditingController(text: initialText);
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final settlement = DebtSettlementModel(
      id: 'stl_${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      date: _selectedDate,
      note: _noteController.text.trim(),
    );

    context.read<DebtBloc>().add(
          AddSettlement(
            debtId: widget.debt.id,
            settlement: settlement,
            logTransaction: _logTransaction,
          ),
        );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final isLent = widget.debt.type == DebtType.lent;
    final remaining = widget.debt.remainingAmount;

    return Padding(
      padding: EdgeInsets.only(
        left: MSizes.defaultSpace,
        right: MSizes.defaultSpace,
        top: MSizes.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + MSizes.md,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: MSizes.md),
              Text(
                'Record Payment',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                isLent
                    ? 'Payment received from ${widget.debt.personName}'
                    : 'Payment made to ${widget.debt.personName}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withValues(alpha: 0.7),
                    ),
              ),
              const SizedBox(height: MSizes.md),
              // Remaining info pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: MSizes.md,
                  vertical: MSizes.sm,
                ),
                decoration: BoxDecoration(
                  color: (isLent ? Colors.green : Colors.redAccent)
                      .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Remaining Balance:',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      MoneyFormat.amount(remaining, symbol, decimals: 0),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isLent ? Colors.green : Colors.redAccent,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Amount field
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount greater than zero';
                  }
                  if (parsed > remaining + 0.01) {
                    return 'Amount exceeds remaining balance of $symbol$remaining';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Payment Amount ($symbol)',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      symbol,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: MColors.primary,
                      ),
                    ),
                  ),
                  suffixIcon: TextButton(
                    onPressed: () {
                      final rem = widget.debt.remainingAmount;
                      _amountController.text = rem == rem.roundToDouble()
                          ? rem.toInt().toString()
                          : rem.toStringAsFixed(2);
                    },
                    child: const Text('Pay Full'),
                  ),
                  filled: true,
                  fillColor: isDark ? MColors.dark : MColors.light,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark
                          ? MColors.outline.withValues(alpha: 0.20)
                          : MColors.outline.withValues(alpha: 0.40),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Date field
              MTextFormField(
                label: 'Payment Date',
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
              // Note field
              MTextFormField(
                controller: _noteController,
                label: 'Note (Optional)',
                hintText: 'e.g. Cash, GPay, partial payment',
                prefixIcon: Icons.note_outlined,
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              // Toggle auto-log transaction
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
                  isLent
                      ? 'Adds an Income transaction of this payment'
                      : 'Adds an Expense transaction of this repayment',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwSections),
              MButton(
                btnTitle: _isSubmitting ? 'Recording...' : 'Confirm Payment',
                width: double.infinity,
                height: 50,
                onTap: _isSubmitting ? null : _submit,
              ),
              const SizedBox(height: MSizes.sm),
            ],
          ),
        ),
      ),
    );
  }
}
