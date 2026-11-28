import 'package:flutter_test/flutter_test.dart';
import 'package:finora/features/tools/utils/financial_formulas.dart';

void main() {
  group('FinancialFormulas', () {
    group('EMI Calculator', () {
      test('calculates standard home loan EMI accurately', () {
        // Loan: 1,000,000, 8.5% interest, 20 years (240 months)
        final result = FinancialFormulas.calculateEmi(
          principal: 1000000,
          annualRate: 8.5,
          tenureMonths: 240,
        );

        // Expected benchmark EMI ~ 8678.23
        expect(result.monthlyEmi, closeTo(8678.23, 0.5));
        expect(result.totalPayment, closeTo(2082775, 100));
        expect(result.totalInterest, closeTo(1082775, 100));
        expect(result.principal, equals(1000000));
        expect(result.interestPercentage + result.principalPercentage,
            closeTo(100.0, 0.1));
      });

      test('handles 0% interest loan as clean division', () {
        final result = FinancialFormulas.calculateEmi(
          principal: 12000,
          annualRate: 0,
          tenureMonths: 12,
        );
        expect(result.monthlyEmi, equals(1000.0));
        expect(result.totalInterest, equals(0.0));
        expect(result.totalPayment, equals(12000.0));
      });

      test('handles edge case inputs gracefully', () {
        final zeroResult = FinancialFormulas.calculateEmi(
          principal: 0,
          annualRate: 8.5,
          tenureMonths: 0,
        );
        expect(zeroResult.monthlyEmi, equals(0.0));
      });
    });

    group('SIP Calculator', () {
      test('calculates 10-year monthly SIP growth accurately', () {
        // 5000/month, 12% return, 10 years (120 months)
        final result = FinancialFormulas.calculateSip(
          monthlyDeposit: 5000,
          annualReturnRate: 12,
          tenureMonths: 120,
        );

        // Total invested: 600,000
        expect(result.totalInvested, equals(600000.0));
        // Benchmark maturity value ~ 1,161,695
        expect(result.totalMaturity, closeTo(1161695.0, 100));
        expect(result.wealthGained, closeTo(561695.0, 100));
        expect(result.investedPercentage + result.gainPercentage,
            closeTo(100.0, 0.1));
      });

      test('handles 0% return SIP', () {
        final result = FinancialFormulas.calculateSip(
          monthlyDeposit: 2000,
          annualReturnRate: 0,
          tenureMonths: 6,
        );
        expect(result.totalInvested, equals(12000.0));
        expect(result.wealthGained, equals(0.0));
        expect(result.totalMaturity, equals(12000.0));
      });
    });

    group('Compound Interest', () {
      test('calculates quarterly compounding lump-sum', () {
        // 100,000, 8% interest, 5 years, Quarterly (4 times/year)
        final result = FinancialFormulas.calculateCompoundInterest(
          principal: 100000,
          annualRate: 8,
          tenureYears: 5,
          frequency: CompoundingFrequency.quarterly,
        );

        // Benchmark future value ~ 148,594.74
        expect(result.futureValue, closeTo(148594.74, 1.0));
        expect(result.totalInterest, closeTo(48594.74, 1.0));
      });

      test('calculates monthly compounding lump-sum', () {
        // 50,000, 6% interest, 3 years, Monthly (12 times/year)
        final result = FinancialFormulas.calculateCompoundInterest(
          principal: 50000,
          annualRate: 6,
          tenureYears: 3,
          frequency: CompoundingFrequency.monthly,
        );

        // Benchmark future value ~ 59,834.03
        expect(result.futureValue, closeTo(59834.03, 1.0));
      });
    });

    group('Savings Goal', () {
      test('calculates required monthly and weekly savings', () {
        // Goal: 120,000, saved: 20,000, 10 months remaining
        final result = FinancialFormulas.calculateSavingsGoal(
          targetAmount: 120000,
          currentSaved: 20000,
          tenureMonths: 10,
        );

        expect(result.amountNeeded, equals(100000.0));
        expect(result.monthlyNeed, equals(10000.0));
        expect(result.progressPercentage, closeTo(16.66, 0.1));
      });

      test('handles goal already reached', () {
        final result = FinancialFormulas.calculateSavingsGoal(
          targetAmount: 50000,
          currentSaved: 60000,
          tenureMonths: 6,
        );

        expect(result.amountNeeded, equals(0.0));
        expect(result.monthlyNeed, equals(0.0));
        expect(result.progressPercentage, equals(100.0));
      });
    });

    group('Yearly Schedules', () {
      test('generates accurate EMI amortization schedule', () {
        final rows = FinancialFormulas.calculateEmiSchedule(
          principal: 100000,
          annualRate: 12,
          tenureMonths: 24,
        );

        expect(rows.length, equals(2));
        expect(rows.first.year, equals(1));
        expect(rows.last.year, equals(2));
        expect(rows.last.endingBalance, closeTo(0.0, 0.1));
        final totalPrincipalPaid =
            rows.fold(0.0, (sum, r) => sum + r.primaryAmount);
        expect(totalPrincipalPaid, closeTo(100000.0, 1.0));
      });

      test('generates accurate SIP growth schedule', () {
        final rows = FinancialFormulas.calculateSipSchedule(
          monthlyDeposit: 5000,
          annualReturnRate: 12,
          tenureMonths: 36,
        );

        expect(rows.length, equals(3));
        expect(rows.first.primaryAmount, equals(60000.0));
        expect(rows.last.endingBalance, greaterThan(180000.0));
      });

      test('generates accurate Compound Interest growth schedule', () {
        final rows = FinancialFormulas.calculateCompoundSchedule(
          principal: 100000,
          annualRate: 10,
          tenureYears: 3,
          frequency: CompoundingFrequency.annually,
        );

        expect(rows.length, equals(3));
        expect(rows[0].year, equals(1));
        expect(rows[0].primaryAmount, equals(100000.0));
        expect(rows[0].secondaryAmount, closeTo(10000.0, 0.1));
        expect(rows[0].endingBalance, closeTo(110000.0, 0.1));

        expect(rows[1].year, equals(2));
        expect(rows[1].secondaryAmount, closeTo(11000.0, 0.1));
        expect(rows[1].endingBalance, closeTo(121000.0, 0.1));

        expect(rows[2].year, equals(3));
        expect(rows[2].secondaryAmount, closeTo(12100.0, 0.1));
        expect(rows[2].endingBalance, closeTo(133100.0, 0.1));
      });
    });
  });
}
