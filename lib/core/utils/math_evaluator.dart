/// A safe, self-contained arithmetic expression evaluator for financial amount inputs.
///
/// Supports:
/// - Addition (+), Subtraction (-), Multiplication (*, ×, x), Division (/, ÷)
/// - Parentheses ( )
/// - Percentage (%) calculations (e.g. 100 + 10% = 110, 100 - 20% = 80, 200 * 5% = 10, 50% = 0.5)
/// - Unary signs (+, -)
/// - Formatted number inputs with commas (e.g. 1,500 + 250)
class MathEvaluator {
  const MathEvaluator._();

  /// Returns true if the [text] contains any arithmetic operator or expression symbols.
  static bool hasOperator(String? text) {
    if (text == null || text.trim().isEmpty) return false;
    final cleaned = text.trim();
    // Exclude leading minus if it's just a negative number with no other operators
    final withoutLeadingMinus =
        cleaned.startsWith('-') ? cleaned.substring(1) : cleaned;
    return withoutLeadingMinus.contains(RegExp(r'[\+\-\*\/\×\÷xX%\(\)]'));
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

  /// Formats the calculated [value] into a clean financial string.
  /// E.g. 150.0 -> "150", 150.5 -> "150.5", 150.25 -> "150.25", 150.256 -> "150.26"
  static String formatResult(double value) {
    final factor = 100.0;
    final rounded = (value * factor).round() / factor;
    if (rounded == rounded.truncateToDouble()) {
      return rounded.toInt().toString();
    }
    final str = rounded.toStringAsFixed(2);
    if (str.endsWith('.00')) {
      return str.substring(0, str.length - 3);
    }
    if (str.endsWith('0')) {
      return str.substring(0, str.length - 1);
    }
    return str;
  }

  static String _sanitize(String input) {
    return input
        .replaceAll(',', '') // Remove thousands separators
        .replaceAll(' ', '') // Remove whitespace
        .replaceAll('×', '*')
        .replaceAll('x', '*')
        .replaceAll('X', '*')
        .replaceAll('÷', '/');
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
          char == '(' ||
          char == ')' ||
          char == '%') {
        tokens.add(_Token(_tokenTypeFromChar(char), char));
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
    _Val left = _parseFactor();

    while (_pos < tokens.length) {
      final token = tokens[_pos];
      if (token.type == _TokenType.multiply) {
        _pos++;
        final right = _parseFactor();
        final leftVal = left.toStandard();
        if (right.isPercent) {
          left = _Val(leftVal * (right.value / 100.0));
        } else {
          left = _Val(leftVal * right.value);
        }
      } else if (token.type == _TokenType.divide) {
        _pos++;
        final right = _parseFactor();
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

    // Parentheses
    if (token.type == _TokenType.leftParen) {
      _pos++;
      final result = _parseExpression();
      if (_pos >= tokens.length || tokens[_pos].type != _TokenType.rightParen) {
        throw const FormatException('Missing closing parenthesis');
      }
      _pos++; // consume ')'
      // Check if percentage immediately follows closing parenthesis e.g. (10 + 5)%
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
