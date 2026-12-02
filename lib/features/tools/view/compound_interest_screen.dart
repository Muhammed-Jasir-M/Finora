import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/tools/utils/financial_formulas.dart';
import 'package:finora/features/tools/widgets/amortization_schedule_sheet.dart';
import 'package:finora/features/tools/widgets/calculator_result_card.dart';
import 'package:finora/features/tools/widgets/calculator_slider_input.dart';
import 'package:finora/shared/widgets/appbar.dart';

class CompoundInterestScreen extends StatefulWidget {
  const CompoundInterestScreen({super.key});

  @override
  State<CompoundInterestScreen> createState() => _CompoundInterestScreenState();
}

class _CompoundInterestScreenState extends State<CompoundInterestScreen> {
  double _principal = 100000;
  double _annualRate = 7.5;
  double _tenureYears = 5;
  CompoundingFrequency _frequency = CompoundingFrequency.quarterly;

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _principal = 100000;
      _annualRate = 7.5;
      _tenureYears = 5;
      _frequency = CompoundingFrequency.quarterly;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final currencySymbol = CurrencyScope.of(context);

    final compoundResult = FinancialFormulas.calculateCompoundInterest(
      principal: _principal,
      annualRate: _annualRate,
      tenureYears: _tenureYears,
      frequency: _frequency,
    );

    final breakdownItems = [
      CalculatorBreakdownItem(
        label: 'Principal Investment',
        formattedAmount: MoneyFormat.amount(_principal, currencySymbol),
        color: MColors.primary,
        percentage: compoundResult.principalPercentage,
        value: _principal,
      ),
      CalculatorBreakdownItem(
        label: 'Total Interest Accrued',
        formattedAmount:
            '+${MoneyFormat.amount(compoundResult.totalInterest, currencySymbol)}',
        color: MColors.incomeGreen,
        percentage: compoundResult.interestPercentage,
        value: compoundResult.totalInterest,
      ),
    ];

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Compound Interest',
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
          // Results & Donut Chart
          CalculatorResultCard(
            primaryLabel: 'Future Value',
            primaryValue:
                MoneyFormat.amount(compoundResult.futureValue, currencySymbol),
            primarySubtext:
                'Interest: +${MoneyFormat.amount(compoundResult.totalInterest, currencySymbol)}',
            breakdownItems: breakdownItems,
            centerChartLabel: 'Compound',
            scheduleButtonLabel: 'View Yearly Growth Schedule',
            onViewSchedule: () {
              final schedule = FinancialFormulas.calculateCompoundSchedule(
                principal: _principal,
                annualRate: _annualRate,
                tenureYears: _tenureYears,
                frequency: _frequency,
              );
              showYearlyScheduleSheet(
                context: context,
                title: 'Compound Growth Schedule',
                subtitle:
                    'Yearly principal vs interest ($_tenureYears years • ${_frequency.label})',
                primaryColumnLabel: 'Principal',
                secondaryColumnLabel: 'Interest',
                balanceColumnLabel: 'Future Value',
                primaryColor: MColors.primary,
                secondaryColor: MColors.incomeGreen,
                rows: schedule,
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwSections),

          // Principal Lump-sum Input
          CalculatorSliderInput(
            label: 'Initial Principal Deposit',
            value: _principal,
            min: 1000,
            max: 50000000,
            divisions: 200,
            step: 10000,
            prefix: currencySymbol,
            onChanged: (val) => setState(() => _principal = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Annual Interest Rate Input
          CalculatorSliderInput(
            label: 'Annual Interest Rate',
            value: _annualRate,
            min: 0.5,
            max: 30.0,
            divisions: 295,
            suffix: '%',
            decimalPlaces: 1,
            onChanged: (val) => setState(() => _annualRate = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Time Period in Years
          CalculatorSliderInput(
            label: 'Investment Period',
            value: _tenureYears,
            min: 1,
            max: 30,
            divisions: 29,
            suffix: 'Yr',
            onChanged: (val) => setState(() => _tenureYears = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Compounding Frequency Selector
          Text(
            'Compounding Frequency',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color:
                  isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: CompoundingFrequency.values.map((freq) {
                final isSelected = _frequency == freq;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(freq.label),
                    selected: isSelected,
                    selectedColor: MColors.primary.withValues(alpha: 0.16),
                    backgroundColor: isDark
                        ? MColors.darkSurfaceSubtle
                        : MColors.lightSurfaceSubtle,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? MColors.primary
                          : (isDark
                              ? MColors.darkInkSecondary
                              : MColors.lightInkSecondary),
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? MColors.primary
                          : (isDark ? MColors.darkBorder : MColors.lightBorder),
                      width: isSelected ? 1.2 : 0.8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _frequency = freq);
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
