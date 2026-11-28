import 'package:flutter_test/flutter_test.dart';
import 'package:finora/core/utils/math_evaluator.dart';

void main() {
  group('MathEvaluator', () {
    test('evaluates simple addition and subtraction', () {
      expect(MathEvaluator.evaluate('100 + 50'), equals(150.0));
      expect(MathEvaluator.evaluate('100 - 25.5'), equals(74.5));
      expect(MathEvaluator.evaluate('10 + 20 + 30'), equals(60.0));
    });

    test('evaluates multiplication and division with standard precedence', () {
      expect(MathEvaluator.evaluate('10 + 5 * 2'), equals(20.0));
      expect(MathEvaluator.evaluate('100 / 4'), equals(25.0));
      expect(MathEvaluator.evaluate('100 ÷ 4'), equals(25.0));
      expect(MathEvaluator.evaluate('10 × 5'), equals(50.0));
      expect(MathEvaluator.evaluate('10 x 5'), equals(50.0));
    });

    test('evaluates expressions with parentheses', () {
      expect(MathEvaluator.evaluate('(10 + 5) * 2'), equals(30.0));
      expect(MathEvaluator.evaluate('100 / (2 + 2)'), equals(25.0));
      expect(MathEvaluator.evaluate('((2 + 3) * (4 + 1))'), equals(25.0));
    });

    test('evaluates percentage expressions', () {
      // 100 + 10% tax = 110
      expect(MathEvaluator.evaluate('100 + 10%'), equals(110.0));
      // 100 - 20% discount = 80
      expect(MathEvaluator.evaluate('100 - 20%'), equals(80.0));
      // 200 * 5% = 10
      expect(MathEvaluator.evaluate('200 * 5%'), equals(10.0));
      // Standalone 50% = 0.5
      expect(MathEvaluator.evaluate('50%'), equals(0.5));
    });

    test('handles commas and spaces', () {
      expect(MathEvaluator.evaluate('1,500 + 250'), equals(1750.0));
      expect(MathEvaluator.evaluate('  10  +   20  '), equals(30.0));
    });

    test('handles unary signs', () {
      expect(MathEvaluator.evaluate('-10 + 25'), equals(15.0));
      expect(MathEvaluator.evaluate('+50 - 20'), equals(30.0));
    });

    test('returns null on invalid or incomplete expressions', () {
      expect(MathEvaluator.evaluate(''), isNull);
      expect(MathEvaluator.evaluate('10 +'), isNull);
      expect(MathEvaluator.evaluate('10 / 0'), isNull);
      expect(MathEvaluator.evaluate('(10 + 5'), isNull);
      expect(MathEvaluator.evaluate('abc + 123'), isNull);
    });

    test('hasOperator detects arithmetic symbols correctly', () {
      expect(MathEvaluator.hasOperator('150'), isFalse);
      expect(
          MathEvaluator.hasOperator('-150'), isFalse); // Single negative number
      expect(MathEvaluator.hasOperator('150 + 20'), isTrue);
      expect(MathEvaluator.hasOperator('100*2'), isTrue);
      expect(MathEvaluator.hasOperator('100/2'), isTrue);
      expect(MathEvaluator.hasOperator('100×2'), isTrue);
      expect(MathEvaluator.hasOperator('100÷2'), isTrue);
      expect(MathEvaluator.hasOperator('100%'), isTrue);
    });

    test('formatResult produces clean output without unnecessary decimals', () {
      expect(MathEvaluator.formatResult(150.0), equals('150'));
      expect(MathEvaluator.formatResult(150.5), equals('150.5'));
      expect(MathEvaluator.formatResult(150.25), equals('150.25'));
      expect(MathEvaluator.formatResult(150.255), equals('150.26'));
    });
  });
}
