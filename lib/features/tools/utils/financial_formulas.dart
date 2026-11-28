import 'dart:math';

/// Immutable result model for Loan EMI calculations.
class EmiResult {
  const EmiResult({
    required this.principal,
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
  });

  final double principal;
  final double monthlyEmi;
  final double totalInterest;
  final double totalPayment;

  double get interestPercentage =>
      totalPayment > 0 ? (totalInterest / totalPayment) * 100 : 0.0;
  double get principalPercentage =>
      totalPayment > 0 ? (principal / totalPayment) * 100 : 0.0;
}

/// Immutable result model for Systematic Investment Plan (SIP) calculations.
class SipResult {
  const SipResult({
    required this.totalInvested,
    required this.wealthGained,
    required this.totalMaturity,
  });

  final double totalInvested;
  final double wealthGained;
  final double totalMaturity;

  double get gainPercentage =>
      totalMaturity > 0 ? (wealthGained / totalMaturity) * 100 : 0.0;
  double get investedPercentage =>
      totalMaturity > 0 ? (totalInvested / totalMaturity) * 100 : 0.0;
}

/// Compounding frequency options for compound interest.
enum CompoundingFrequency {
  annually('Annually', 1),
  semiAnnually('Semi-Annually', 2),
  quarterly('Quarterly', 4),
  monthly('Monthly', 12);

  const CompoundingFrequency(this.label, this.timesPerYear);
  final String label;
  final int timesPerYear;
}

/// Immutable result model for Compound Interest calculations.
class CompoundResult {
  const CompoundResult({
    required this.principal,
    required this.totalInterest,
    required this.futureValue,
  });

  final double principal;
  final double totalInterest;
  final double futureValue;

  double get interestPercentage =>
      futureValue > 0 ? (totalInterest / futureValue) * 100 : 0.0;
  double get principalPercentage =>
      futureValue > 0 ? (principal / futureValue) * 100 : 0.0;
}

/// Immutable result model for Savings Goal calculations.
class SavingsGoalResult {
  const SavingsGoalResult({
    required this.targetAmount,
    required this.currentSaved,
    required this.amountNeeded,
    required this.monthlyNeed,
    required this.weeklyNeed,
  });

  final double targetAmount;
  final double currentSaved;
  final double amountNeeded;
  final double monthlyNeed;
  final double weeklyNeed;

  double get progressPercentage => targetAmount > 0
      ? (currentSaved / targetAmount).clamp(0.0, 1.0) * 100
      : 0.0;
}

/// Pure, deterministic financial formulas for personal planning.
class FinancialFormulas {
  const FinancialFormulas._();

  /// Calculates Loan EMI and payment breakdown.
  ///
  /// [principal]: Loan amount.
  /// [annualRate]: Annual interest rate in percentage (e.g. 8.5 for 8.5%).
  /// [tenureMonths]: Duration in months.
  static EmiResult calculateEmi({
    required double principal,
    required double annualRate,
    required int tenureMonths,
  }) {
    if (principal <= 0 || tenureMonths <= 0) {
      return const EmiResult(
        principal: 0,
        monthlyEmi: 0,
        totalInterest: 0,
        totalPayment: 0,
      );
    }

    if (annualRate <= 0) {
      final emi = principal / tenureMonths;
      return EmiResult(
        principal: principal,
        monthlyEmi: emi,
        totalInterest: 0,
        totalPayment: principal,
      );
    }

    final monthlyRate = (annualRate / 100.0) / 12.0;
    final factor = pow(1.0 + monthlyRate, tenureMonths).toDouble();
    final emi = (principal * monthlyRate * factor) / (factor - 1.0);
    final totalPayment = emi * tenureMonths;
    final totalInterest = totalPayment - principal;

    return EmiResult(
      principal: principal,
      monthlyEmi: emi,
      totalInterest: totalInterest > 0 ? totalInterest : 0,
      totalPayment: totalPayment,
    );
  }

  /// Calculates Systematic Investment Plan (SIP) returns and maturity value.
  ///
  /// [monthlyDeposit]: Regular monthly contribution amount.
  /// [annualReturnRate]: Expected annual return percentage (e.g. 12 for 12%).
  /// [tenureMonths]: Investment duration in months.
  static SipResult calculateSip({
    required double monthlyDeposit,
    required double annualReturnRate,
    required int tenureMonths,
  }) {
    final totalInvested = monthlyDeposit * tenureMonths;

    if (monthlyDeposit <= 0 || tenureMonths <= 0) {
      return const SipResult(
        totalInvested: 0,
        wealthGained: 0,
        totalMaturity: 0,
      );
    }

    if (annualReturnRate <= 0) {
      return SipResult(
        totalInvested: totalInvested,
        wealthGained: 0,
        totalMaturity: totalInvested,
      );
    }

    final monthlyRate = (annualReturnRate / 100.0) / 12.0;
    final factor = pow(1.0 + monthlyRate, tenureMonths).toDouble();
    final maturity =
        monthlyDeposit * ((factor - 1.0) / monthlyRate) * (1.0 + monthlyRate);
    final wealthGained = maturity - totalInvested;

    return SipResult(
      totalInvested: totalInvested,
      wealthGained: wealthGained > 0 ? wealthGained : 0,
      totalMaturity: maturity,
    );
  }

  /// Calculates Lump-sum Compound Interest.
  ///
  /// [principal]: Initial lump-sum investment.
  /// [annualRate]: Annual interest rate percentage (e.g. 7.5 for 7.5%).
  /// [tenureYears]: Duration in years.
  /// [frequency]: Compounding frequency (e.g. Annually, Quarterly, Monthly).
  static CompoundResult calculateCompoundInterest({
    required double principal,
    required double annualRate,
    required double tenureYears,
    required CompoundingFrequency frequency,
  }) {
    if (principal <= 0 || tenureYears <= 0) {
      return const CompoundResult(
        principal: 0,
        totalInterest: 0,
        futureValue: 0,
      );
    }

    if (annualRate <= 0) {
      return CompoundResult(
        principal: principal,
        totalInterest: 0,
        futureValue: principal,
      );
    }

    final rateDecimal = annualRate / 100.0;
    final n = frequency.timesPerYear.toDouble();
    final exponent = n * tenureYears;
    final futureValue = principal * pow(1.0 + (rateDecimal / n), exponent);
    final totalInterest = futureValue - principal;

    return CompoundResult(
      principal: principal,
      totalInterest: totalInterest > 0 ? totalInterest : 0,
      futureValue: futureValue,
    );
  }

  /// Calculates required monthly and weekly savings to reach a financial goal.
  ///
  /// [targetAmount]: Total money needed for the goal.
  /// [currentSaved]: Amount already saved towards the goal.
  /// [tenureMonths]: Time remaining in months.
  static SavingsGoalResult calculateSavingsGoal({
    required double targetAmount,
    required double currentSaved,
    required int tenureMonths,
  }) {
    final amountNeeded =
        targetAmount > currentSaved ? targetAmount - currentSaved : 0.0;

    if (tenureMonths <= 0 || amountNeeded <= 0) {
      return SavingsGoalResult(
        targetAmount: targetAmount,
        currentSaved: currentSaved,
        amountNeeded: amountNeeded,
        monthlyNeed: amountNeeded,
        weeklyNeed: amountNeeded,
      );
    }

    final monthlyNeed = amountNeeded / tenureMonths;
    // Average 4.333 weeks in a month
    final weeklyNeed = amountNeeded / (tenureMonths * 4.33333);

    return SavingsGoalResult(
      targetAmount: targetAmount,
      currentSaved: currentSaved,
      amountNeeded: amountNeeded,
      monthlyNeed: monthlyNeed,
      weeklyNeed: weeklyNeed,
    );
  }

  /// Generates a year-by-year EMI amortization schedule.
  static List<YearlyScheduleRow> calculateEmiSchedule({
    required double principal,
    required double annualRate,
    required int tenureMonths,
  }) {
    if (principal <= 0 || tenureMonths <= 0) return const [];

    final emiResult = calculateEmi(
      principal: principal,
      annualRate: annualRate,
      tenureMonths: tenureMonths,
    );
    final emi = emiResult.monthlyEmi;
    final monthlyRate = annualRate > 0 ? (annualRate / 100.0) / 12.0 : 0.0;

    double balance = principal;
    final rows = <YearlyScheduleRow>[];
    int monthIndex = 0;
    int year = 1;

    while (monthIndex < tenureMonths && balance > 0.01) {
      double yearlyPrincipal = 0;
      double yearlyInterest = 0;

      for (int m = 0; m < 12 && monthIndex < tenureMonths; m++) {
        final interest = balance * monthlyRate;
        double principalPaid = emi - interest;
        if (principalPaid > balance) {
          principalPaid = balance;
        }
        balance -= principalPaid;
        yearlyPrincipal += principalPaid;
        yearlyInterest += interest;
        monthIndex++;
      }

      rows.add(
        YearlyScheduleRow(
          year: year,
          primaryAmount: yearlyPrincipal,
          secondaryAmount: yearlyInterest,
          endingBalance: balance < 0.01 ? 0 : balance,
        ),
      );
      year++;
    }

    return rows;
  }

  /// Generates a year-by-year SIP growth schedule.
  static List<YearlyScheduleRow> calculateSipSchedule({
    required double monthlyDeposit,
    required double annualReturnRate,
    required int tenureMonths,
  }) {
    if (monthlyDeposit <= 0 || tenureMonths <= 0) return const [];

    final monthlyRate =
        annualReturnRate > 0 ? (annualReturnRate / 100.0) / 12.0 : 0.0;

    double totalBalance = 0;
    double cumulativeInvested = 0;
    final rows = <YearlyScheduleRow>[];
    int monthIndex = 0;
    int year = 1;

    while (monthIndex < tenureMonths) {
      double yearlyInvested = 0;
      double yearlyReturns = 0;

      for (int m = 0; m < 12 && monthIndex < tenureMonths; m++) {
        totalBalance += monthlyDeposit;
        cumulativeInvested += monthlyDeposit;
        yearlyInvested += monthlyDeposit;
        final monthlyGain = totalBalance * monthlyRate;
        totalBalance += monthlyGain;
        yearlyReturns += monthlyGain;
        monthIndex++;
      }

      rows.add(
        YearlyScheduleRow(
          year: year,
          primaryAmount: yearlyInvested,
          secondaryAmount: yearlyReturns,
          endingBalance: totalBalance,
          cumulativeInvested: cumulativeInvested,
        ),
      );
      year++;
    }

    return rows;
  }

  /// Generates a year-by-year Compound Interest growth schedule.
  static List<YearlyScheduleRow> calculateCompoundSchedule({
    required double principal,
    required double annualRate,
    required double tenureYears,
    required CompoundingFrequency frequency,
  }) {
    if (principal <= 0 || tenureYears <= 0) return const [];

    final rows = <YearlyScheduleRow>[];
    final totalYears = tenureYears.ceil();
    double previousBalance = principal;

    for (int y = 1; y <= totalYears; y++) {
      final currentTenure = min(y.toDouble(), tenureYears);
      final result = calculateCompoundInterest(
        principal: principal,
        annualRate: annualRate,
        tenureYears: currentTenure,
        frequency: frequency,
      );
      final yearlyInterest = result.futureValue - previousBalance;
      previousBalance = result.futureValue;

      rows.add(
        YearlyScheduleRow(
          year: y,
          primaryAmount: principal,
          secondaryAmount: yearlyInterest > 0 ? yearlyInterest : 0,
          endingBalance: result.futureValue,
          cumulativeInvested: principal,
        ),
      );
    }

    return rows;
  }
}

/// Represents one year in an amortization or investment growth schedule.
class YearlyScheduleRow {
  const YearlyScheduleRow({
    required this.year,
    required this.primaryAmount,
    required this.secondaryAmount,
    required this.endingBalance,
    this.cumulativeInvested,
  });

  final int year;
  final double primaryAmount;
  final double secondaryAmount;
  final double endingBalance;
  final double? cumulativeInvested;
}
