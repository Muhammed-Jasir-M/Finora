import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/tools/utils/financial_formulas.dart';
import 'package:finora/features/tools/widgets/amortization_schedule_sheet.dart';
import 'package:finora/features/tools/widgets/calculator_result_card.dart';
import 'package:finora/features/tools/widgets/calculator_slider_input.dart';
import 'package:finora/shared/widgets/appbar.dart';

class EmiCalculatorScreen extends StatefulWidget {
  const EmiCalculatorScreen({super.key});

  @override
  State<EmiCalculatorScreen> createState() => _EmiCalculatorScreenState();
}

class _EmiCalculatorScreenState extends State<EmiCalculatorScreen> {
  double _principal = 1000000;
  double _annualRate = 8.5;
  int _tenureYears = 20;
  bool _isTenureInYears = true;
  int _tenureMonths = 240;

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _principal = 1000000;
      _annualRate = 8.5;
      _tenureYears = 20;
      _isTenureInYears = true;
      _tenureMonths = 240;
    });
  }

  void _updateTenure(double val) {
    setState(() {
      if (_isTenureInYears) {
        _tenureYears = val.round();
        _tenureMonths = _tenureYears * 12;
      } else {
        _tenureMonths = val.round();
        _tenureYears = (_tenureMonths / 12).ceil();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = CurrencyScope.of(context);

    final emiResult = FinancialFormulas.calculateEmi(
      principal: _principal,
      annualRate: _annualRate,
      tenureMonths: _tenureMonths,
    );

    final breakdownItems = [
      CalculatorBreakdownItem(
        label: 'Principal Amount',
        formattedAmount: MoneyFormat.amount(_principal, currencySymbol),
        color: MColors.primary,
        percentage: emiResult.principalPercentage,
        value: _principal,
      ),
      CalculatorBreakdownItem(
        label: 'Total Interest',
        formattedAmount:
            MoneyFormat.amount(emiResult.totalInterest, currencySymbol),
        color: MColors.expenseRed,
        percentage: emiResult.interestPercentage,
        value: emiResult.totalInterest,
      ),
    ];

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'EMI / Loan Calculator',
        showBackArrow: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Defaults',
            onPressed: _reset,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        children: [
          // Results & Visual Donut Chart Card
          CalculatorResultCard(
            primaryLabel: 'Monthly Loan EMI',
            primaryValue:
                '${MoneyFormat.amount(emiResult.monthlyEmi, currencySymbol)} / mo',
            primarySubtext:
                'Total: ${MoneyFormat.amount(emiResult.totalPayment, currencySymbol)}',
            breakdownItems: breakdownItems,
            centerChartLabel: 'Loan',
            scheduleButtonLabel: 'View Amortization Schedule',
            onViewSchedule: () {
              final schedule = FinancialFormulas.calculateEmiSchedule(
                principal: _principal,
                annualRate: _annualRate,
                tenureMonths: _tenureMonths,
              );
              showYearlyScheduleSheet(
                context: context,
                title: 'Amortization Schedule',
                subtitle:
                    'Yearly principal vs interest breakdown ($_tenureMonths months)',
                primaryColumnLabel: 'Principal',
                secondaryColumnLabel: 'Interest',
                balanceColumnLabel: 'Balance',
                primaryColor: MColors.primary,
                secondaryColor: MColors.expenseRed,
                rows: schedule,
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwSections),

          // Loan Amount Input
          CalculatorSliderInput(
            label: 'Loan Amount',
            value: _principal,
            min: 10000,
            max: 20000000,
            divisions: 200,
            prefix: currencySymbol,
            onChanged: (val) => setState(() => _principal = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Interest Rate Input
          CalculatorSliderInput(
            label: 'Interest Rate (P.A.)',
            value: _annualRate,
            min: 1.0,
            max: 30.0,
            divisions: 290,
            suffix: '%',
            decimalPlaces: 1,
            onChanged: (val) => setState(() => _annualRate = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Loan Tenure (with Years/Months toggle)
          CalculatorSliderInput(
            label: 'Loan Tenure',
            value: _isTenureInYears
                ? _tenureYears.toDouble()
                : _tenureMonths.toDouble(),
            min: 1,
            max: _isTenureInYears ? 30 : 360,
            divisions: _isTenureInYears ? 29 : 359,
            suffix: _isTenureInYears ? 'Yr' : 'Mo',
            trailingLabel: _isTenureInYears
                ? '($_tenureMonths Months)'
                : '(${(_tenureMonths / 12).toStringAsFixed(1)} Years)',
            onChanged: _updateTenure,
          ),
          const SizedBox(height: 8),

          // Quick Tenure Presets Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [5, 10, 15, 20, 25, 30].map((years) {
                final isSelected = _tenureYears == years && _isTenureInYears;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    label: Text('${years}Y'),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? MColors.primary : null,
                    ),
                    backgroundColor: isSelected
                        ? MColors.primary.withValues(alpha: 0.14)
                        : null,
                    side: isSelected
                        ? const BorderSide(color: MColors.primary, width: 1.0)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _isTenureInYears = true;
                        _tenureYears = years;
                        _tenureMonths = years * 12;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
