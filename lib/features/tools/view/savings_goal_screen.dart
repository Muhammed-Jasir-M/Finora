import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/tools/utils/financial_formulas.dart';
import 'package:finora/features/tools/widgets/calculator_result_card.dart';
import 'package:finora/features/tools/widgets/calculator_slider_input.dart';
import 'package:finora/shared/widgets/appbar.dart';

class SavingsGoalScreen extends StatefulWidget {
  const SavingsGoalScreen({super.key});

  @override
  State<SavingsGoalScreen> createState() => _SavingsGoalScreenState();
}

class _SavingsGoalScreenState extends State<SavingsGoalScreen> {
  double _targetAmount = 100000;
  double _currentSaved = 15000;
  int _tenureMonths = 12;

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _targetAmount = 100000;
      _currentSaved = 15000;
      _tenureMonths = 12;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = CurrencyScope.of(context);

    final goalResult = FinancialFormulas.calculateSavingsGoal(
      targetAmount: _targetAmount,
      currentSaved: _currentSaved,
      tenureMonths: _tenureMonths,
    );

    final remainingPercentage =
        (100.0 - goalResult.progressPercentage).clamp(0.0, 100.0);

    final breakdownItems = [
      CalculatorBreakdownItem(
        label: 'Already Saved',
        formattedAmount: MoneyFormat.amount(_currentSaved, currencySymbol),
        color: MColors.incomeGreen,
        percentage: goalResult.progressPercentage,
        value: _currentSaved,
      ),
      CalculatorBreakdownItem(
        label: 'Remaining Need',
        formattedAmount:
            MoneyFormat.amount(goalResult.amountNeeded, currencySymbol),
        color: MColors.secondary,
        percentage: remainingPercentage,
        value: goalResult.amountNeeded,
      ),
    ];

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Savings Goal Planner',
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
          // Results & Donut Chart Card
          CalculatorResultCard(
            primaryLabel: 'Monthly Savings Needed',
            primaryValue:
                '${MoneyFormat.amount(goalResult.monthlyNeed, currencySymbol)} / mo',
            primarySubtext:
                '~${MoneyFormat.amount(goalResult.weeklyNeed, currencySymbol)} / week',
            breakdownItems: breakdownItems,
            centerChartLabel: '${goalResult.progressPercentage.round()}% Saved',
          ),
          const SizedBox(height: MSizes.spaceBtwSections),

          // Target Goal Amount Input
          CalculatorSliderInput(
            label: 'Target Goal Amount',
            value: _targetAmount,
            min: 1000,
            max: 10000000,
            divisions: 200,
            prefix: currencySymbol,
            onChanged: (val) {
              setState(() {
                _targetAmount = val;
                if (_currentSaved > _targetAmount) {
                  _currentSaved = _targetAmount;
                }
              });
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Current Saved Input
          CalculatorSliderInput(
            label: 'Already Saved',
            value: _currentSaved,
            min: 0,
            max: _targetAmount > 0 ? _targetAmount : 1000,
            divisions: 200,
            prefix: currencySymbol,
            onChanged: (val) => setState(() => _currentSaved = val),
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // Target Timeline in Months
          CalculatorSliderInput(
            label: 'Target Timeline',
            value: _tenureMonths.toDouble(),
            min: 1,
            max: 120,
            divisions: 119,
            suffix: 'Mo',
            trailingLabel: '(${(_tenureMonths / 12).toStringAsFixed(1)} Years)',
            onChanged: (val) => setState(() => _tenureMonths = val.round()),
          ),
        ],
      ),
    );
  }
}
