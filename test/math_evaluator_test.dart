import 'dart:math';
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
      expect(MathEvaluator.evaluate('100 + 10%'), equals(110.0));
      expect(MathEvaluator.evaluate('100 - 20%'), equals(80.0));
      expect(MathEvaluator.evaluate('200 * 5%'), equals(10.0));
      expect(MathEvaluator.evaluate('50%'), equals(0.5));
    });

    test('evaluates scientific operations (power, sqrt, constants)', () {
      // Power
      expect(MathEvaluator.evaluate('2 ^ 3'), equals(8.0));
      expect(MathEvaluator.evaluate('10 ^ 2'), equals(100.0));
      expect(MathEvaluator.evaluate('5 ^ 0'), equals(1.0));

      // Square root
      expect(MathEvaluator.evaluate('√16'), equals(4.0));
      expect(MathEvaluator.evaluate('sqrt(25)'), equals(5.0));
      expect(MathEvaluator.evaluate('√(9 + 16)'), equals(5.0));

      // Constants
      expect(MathEvaluator.evaluate('π'), closeTo(pi, 1e-6));
      expect(MathEvaluator.evaluate('2 * pi'), closeTo(2 * pi, 1e-6));
      expect(MathEvaluator.evaluate('e'), closeTo(e, 1e-6));
    });

    test('handles commas and spaces', () {
      expect(MathEvaluator.evaluate('1,500 + 250'), equals(1750.0));
      expect(MathEvaluator.evaluate('  10  +   20  '), equals(30.0));
    });

    test('handles unary signs', () {
      expect(MathEvaluator.evaluate('-10 + 25'), equals(15.0));
      expect(MathEvaluator.evaluate('+50 - 20'), equals(30.0));
      expect(MathEvaluator.evaluate('856 - -4'), equals(860.0));
      expect(MathEvaluator.evaluate('802 - -2'), equals(804.0));
      expect(MathEvaluator.evaluate('10 * -5'), equals(-50.0));
      expect(MathEvaluator.evaluate('100 / -4'), equals(-25.0));
    });

    test('returns null on invalid or incomplete expressions', () {
      expect(MathEvaluator.evaluate(''), isNull);
      expect(MathEvaluator.evaluate('10 +'), isNull);
      expect(MathEvaluator.evaluate('10 / 0'), isNull);
      expect(MathEvaluator.evaluate('(10 + 5'), isNull);
      expect(MathEvaluator.evaluate('√-4'), isNull);
      expect(MathEvaluator.evaluate('abc + 123'), isNull);
    });

    test('hasOperator detects arithmetic and scientific symbols', () {
      expect(MathEvaluator.hasOperator('150'), isFalse);
      expect(MathEvaluator.hasOperator('-150'), isFalse);
      expect(MathEvaluator.hasOperator('150 + 20'), isTrue);
      expect(MathEvaluator.hasOperator('2 ^ 4'), isTrue);
      expect(MathEvaluator.hasOperator('√16'), isTrue);
      expect(MathEvaluator.hasOperator('pi * 2'), isTrue);
    });

    test('formatResult produces clean output', () {
      expect(MathEvaluator.formatResult(150.0), equals('150'));
      expect(MathEvaluator.formatResult(150.5), equals('150.5'));
      expect(MathEvaluator.formatResult(150.25), equals('150.25'));
      expect(MathEvaluator.formatResult(150.256), equals('150.26'));
    });
  });
}
