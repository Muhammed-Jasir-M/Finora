import 'package:material_ui/material_ui.dart';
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

class SipCalculatorScreen extends StatefulWidget {
  const SipCalculatorScreen({super.key});

  @override
  State<SipCalculatorScreen> createState() => _SipCalculatorScreenState();
}

class _SipCalculatorScreenState extends State<SipCalculatorScreen> {
  double _monthlyDeposit = 5000;
  double _expectedReturnRate = 12.0;
  int _tenureYears = 10;

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _monthlyDeposit = 5000;
      _expectedReturnRate = 12.0;
      _tenureYears = 10;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = CurrencyScope.of(context);
    final tenureMonths = _tenureYears * 12;

    final sipResult = FinancialFormulas.calculateSip(
      monthlyDeposit: _monthlyDeposit,
      annualReturnRate: _expectedReturnRate,
      tenureMonths: tenureMonths,
    );

    final breakdownItems = [
      CalculatorBreakdownItem(
        label: 'Invested Amount',
        formattedAmount:
            MoneyFormat.amount(sipResult.totalInvested, currencySymbol),
        color: MColors.primary,
        percentage: sipResult.investedPercentage,
        value: sipResult.totalInvested,
      ),
      CalculatorBreakdownItem(
        label: 'Est. Wealth Gained',
        formattedAmount:
            '+${MoneyFormat.amount(sipResult.wealthGained, currencySymbol)}',
        color: MColors.incomeGreen,
        percentage: sipResult.gainPercentage,
        value: sipResult.wealthGained,
      ),
    ];

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'SIP Investment Calculator',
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
          // Result Donut Chart Card
          CalculatorResultCard(
            primaryLabel: 'Expected Maturity Value',
            primaryValue:
                MoneyFormat.amount(sipResult.totalMaturity, currencySymbol),
            primarySubtext:
                'Gains: +${MoneyFormat.amount(sipResult.wealthGained, currencySymbol)}',
            breakdownItems: breakdownItems,
            centerChartLabel: 'Maturity',
            scheduleButtonLabel: 'View Yearly Growth Schedule',
            onViewSchedule: () {
              final schedule = FinancialFormulas.calculateSipSchedule(
                monthlyDeposit: _monthlyDeposit,
                annualReturnRate: _expectedReturnRate,
                tenureMonths: _tenureYears * 12,
              );
              showYearlyScheduleSheet(
                context: context,
                title: 'SIP Growth Schedule',
                subtitle: 'Yearly investment vs wealth gained ($_tenureYears years)',
                primaryColumnLabel: 'Invested',
                secondaryColumnLabel: 'Returns',
                balanceColumnLabel: 'Value',
                primaryColor: MColors.primary,
                secondaryColor: MColors.incomeGreen,
                rows: schedule,
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwSections),

          // Monthly Investment Input
          CalculatorSliderInput(
            label: 'Monthly Investment',
            value: _monthlyDeposit,
            min: 500,
            max: 500000,
            divisions: 200,
            step: 500,
            prefix: currencySymbol,
            onChanged: (val) => setState(() => _monthlyDeposit = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Expected Return Rate
          CalculatorSliderInput(
            label: 'Expected Return Rate (P.A.)',
            value: _expectedReturnRate,
            min: 1.0,
            max: 35.0,
            divisions: 340,
            suffix: '%',
            decimalPlaces: 1,
            onChanged: (val) => setState(() => _expectedReturnRate = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Investment Period
          CalculatorSliderInput(
            label: 'Investment Period',
            value: _tenureYears.toDouble(),
            min: 1,
            max: 40,
            divisions: 39,
            suffix: 'Yr',
            trailingLabel: '(${_tenureYears * 12} Months)',
            onChanged: (val) => setState(() => _tenureYears = val.round()),
          ),
          const SizedBox(height: 8),

          // Quick Tenure Presets Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [3, 5, 10, 15, 20, 25].map((years) {
                final isSelected = _tenureYears == years;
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
                      setState(() => _tenureYears = years);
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
