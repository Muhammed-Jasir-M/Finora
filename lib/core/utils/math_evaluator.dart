import 'dart:math';

/// A safe, self-contained arithmetic and scientific expression evaluator.
///
/// Supports:
/// - Addition (+), Subtraction (-), Multiplication (*, ×, x), Division (/, ÷)
/// - Exponentiation / Power (^)
/// - Square Root (√, sqrt)
/// - Mathematical Constants: π (pi), e
/// - Parentheses ( )
/// - Percentage (%) calculations (e.g. 100 + 10% = 110, 100 - 20% = 80, 200 * 5% = 10, 50% = 0.5)
/// - Unary signs (+, -)
/// - Formatted number inputs with commas (e.g. 1,500 + 250)
class MathEvaluator {
  const MathEvaluator._();

  /// Returns true if the [text] contains any arithmetic or scientific operator.
  static bool hasOperator(String? text) {
    if (text == null || text.trim().isEmpty) return false;
    final cleaned = text.trim();
    final withoutLeadingMinus =
        cleaned.startsWith('-') ? cleaned.substring(1) : cleaned;
    return withoutLeadingMinus.contains(
        RegExp(r'[\+\-\*\/\×\÷xX%\(\)\^\√]|sqrt|pi|e', caseSensitive: false));
  }

  /// Evaluates the [expression] string and returns the computed [double],
  /// or `null` if the expression is invalid, incomplete, or divides by zero.
  static double? evaluate(String? expression) {
    if (expression == null) return null;
    final cleaned = _sanitize(expression);
    if (cleaned.isEmpty) return null;

    try {
      final tokens = _tokenize(cleaned);
      if (tokens.isEmpty) return null;
      final parser = _Parser(tokens);
      final result = parser.parse();
      if (result.isInfinite || result.isNaN) return null;
      return result;
    } catch (_) {
      return null;
    }
  }

  /// Formats the calculated [value] into a clean financial or scientific string.
  static String formatResult(double value, {int maxDecimals = 6}) {
    if (value.isInfinite || value.isNaN) return 'Error';

    // Round to maxDecimals
    final factor = pow(10, maxDecimals).toDouble();
    final rounded = (value * factor).round() / factor;

    if (rounded == rounded.truncateToDouble()) {
      return rounded.toInt().toString();
    }

    // If close to 2 decimal places (standard financial), round to 2 decimals
    final rounded2 = (value * 100.0).round() / 100.0;
    if ((value - rounded2).abs() < 0.005) {
      final str2 = rounded2.toStringAsFixed(2);
      if (str2.endsWith('.00')) return str2.substring(0, str2.length - 3);
      if (str2.endsWith('0')) return str2.substring(0, str2.length - 1);
      return str2;
    }

    final str = rounded.toStringAsFixed(maxDecimals);
    var trimmed = str;
    while (trimmed.contains('.') &&
        (trimmed.endsWith('0') || trimmed.endsWith('.'))) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static String _sanitize(String input) {
    return input
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('×', '*')
        .replaceAll('x', '*')
        .replaceAll('X', '*')
        .replaceAll('÷', '/')
        .replaceAll('sqrt', '√')
        .replaceAll('PI', 'π')
        .replaceAll('pi', 'π')
        .replaceAll('E', 'e');
  }

  static List<_Token> _tokenize(String input) {
    final tokens = <_Token>[];
    int i = 0;

    while (i < input.length) {
      final char = input[i];

      if (char == '+' ||
          char == '-' ||
          char == '*' ||
          char == '/' ||
          char == '^' ||
          char == '√' ||
          char == '(' ||
          char == ')' ||
          char == '%') {
        tokens.add(_Token(_tokenTypeFromChar(char), char));
        i++;
      } else if (char == 'π') {
        tokens.add(const _Token(_TokenType.pi, 'π'));
        i++;
      } else if (char == 'e') {
        tokens.add(const _Token(_TokenType.e, 'e'));
        i++;
      } else if (_isDigitOrDot(char)) {
        final buffer = StringBuffer();
        bool hasDot = false;
        while (i < input.length && _isDigitOrDot(input[i])) {
          if (input[i] == '.') {
            if (hasDot) break;
            hasDot = true;
          }
          buffer.write(input[i]);
          i++;
        }
        tokens.add(_Token(_TokenType.number, buffer.toString()));
      } else {
        throw const FormatException('Invalid character');
      }
    }

    return tokens;
  }

  static bool _isDigitOrDot(String char) {
    return (char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57) ||
        char == '.';
  }

  static _TokenType _tokenTypeFromChar(String char) {
    switch (char) {
      case '+':
        return _TokenType.plus;
      case '-':
        return _TokenType.minus;
      case '*':
        return _TokenType.multiply;
      case '/':
        return _TokenType.divide;
      case '^':
        return _TokenType.power;
      case '√':
        return _TokenType.sqrt;
      case '(':
        return _TokenType.leftParen;
      case ')':
        return _TokenType.rightParen;
      case '%':
        return _TokenType.percent;
      default:
        throw const FormatException('Unknown operator');
    }
  }
}

enum _TokenType {
  number,
  plus,
  minus,
  multiply,
  divide,
  power,
  sqrt,
  pi,
  e,
  leftParen,
  rightParen,
  percent,
}

class _Token {
  final _TokenType type;
  final String text;

  const _Token(this.type, this.text);
}

class _Val {
  final double value;
  final bool isPercent;

  const _Val(this.value, {this.isPercent = false});

  double toStandard() => isPercent ? value / 100.0 : value;
}

class _Parser {
  final List<_Token> tokens;
  int _pos = 0;

  _Parser(this.tokens);

  double parse() {
    final result = _parseExpression();
    if (_pos < tokens.length) {
      throw const FormatException('Unexpected tokens remaining');
    }
    return result.toStandard();
  }

  _Val _parseExpression() {
    _Val left = _parseTerm();

    while (_pos < tokens.length) {
      final token = tokens[_pos];
      if (token.type == _TokenType.plus) {
        _pos++;
        final right = _parseTerm();
        final leftVal = left.toStandard();
        if (right.isPercent) {
          left = _Val(leftVal + (leftVal * (right.value / 100.0)));
        } else {
          left = _Val(leftVal + right.value);
        }
      } else if (token.type == _TokenType.minus) {
        _pos++;
        final right = _parseTerm();
        final leftVal = left.toStandard();
        if (right.isPercent) {
          left = _Val(leftVal - (leftVal * (right.value / 100.0)));
        } else {
          left = _Val(leftVal - right.value);
        }
      } else {
        break;
      }
    }

    return left;
  }

  _Val _parseTerm() {
    _Val left = _parsePower();

    while (_pos < tokens.length) {
      final token = tokens[_pos];
      if (token.type == _TokenType.multiply) {
        _pos++;
        final right = _parsePower();
        final leftVal = left.toStandard();
        if (right.isPercent) {
          left = _Val(leftVal * (right.value / 100.0));
        } else {
          left = _Val(leftVal * right.value);
        }
      } else if (token.type == _TokenType.divide) {
        _pos++;
        final right = _parsePower();
        final divisor = right.isPercent ? right.value / 100.0 : right.value;
        if (divisor == 0) {
          throw const FormatException('Division by zero');
        }
        left = _Val(left.toStandard() / divisor);
      } else {
        break;
      }
    }

    return left;
  }

  _Val _parsePower() {
    _Val left = _parseFactor();

    while (_pos < tokens.length) {
      final token = tokens[_pos];
      if (token.type == _TokenType.power) {
        _pos++;
        final right = _parseFactor();
        final result = pow(left.toStandard(), right.toStandard()).toDouble();
        left = _Val(result);
      } else {
        break;
      }
    }

    return left;
  }

  _Val _parseFactor() {
    if (_pos >= tokens.length) {
      throw const FormatException('Unexpected end of input');
    }

    final token = tokens[_pos];

    // Unary plus
    if (token.type == _TokenType.plus) {
      _pos++;
      return _parseFactor();
    }

    // Unary minus
    if (token.type == _TokenType.minus) {
      _pos++;
      final factor = _parseFactor();
      return _Val(-factor.value, isPercent: factor.isPercent);
    }

    // Square root: e.g. √16 or √(9 + 16)
    if (token.type == _TokenType.sqrt) {
      _pos++;
      final inner = _parseFactor();
      final val = inner.toStandard();
      if (val < 0) throw const FormatException('Negative square root');
      return _Val(sqrt(val));
    }

    // Constant PI
    if (token.type == _TokenType.pi) {
      _pos++;
      return const _Val(pi);
    }

    // Constant e
    if (token.type == _TokenType.e) {
      _pos++;
      return const _Val(e);
    }

    // Parentheses
    if (token.type == _TokenType.leftParen) {
      _pos++;
      final result = _parseExpression();
      if (_pos >= tokens.length || tokens[_pos].type != _TokenType.rightParen) {
        throw const FormatException('Missing closing parenthesis');
      }
      _pos++;
      if (_pos < tokens.length && tokens[_pos].type == _TokenType.percent) {
        _pos++;
        return _Val(result.toStandard(), isPercent: true);
      }
      return _Val(result.toStandard());
    }

    // Number
    if (token.type == _TokenType.number) {
      _pos++;
      final num = double.parse(token.text);
      if (_pos < tokens.length && tokens[_pos].type == _TokenType.percent) {
        _pos++;
        return _Val(num, isPercent: true);
      }
      return _Val(num);
    }

    throw const FormatException('Expected number or expression');
  }
}
