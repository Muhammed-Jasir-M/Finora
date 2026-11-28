import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';
import 'package:finora/shared/widgets/appbar.dart';

class GeneralCalculatorScreen extends StatefulWidget {
  const GeneralCalculatorScreen({super.key});

  @override
  State<GeneralCalculatorScreen> createState() =>
      _GeneralCalculatorScreenState();
}

class _GeneralCalculatorScreenState extends State<GeneralCalculatorScreen> {
  String _expression = '';
  String _liveResult = '';
  bool _isScientific = false;

  void _onInput(String char) {
    HapticFeedback.lightImpact();
    setState(() {
      _expression += char;
      _updateLiveResult();
    });
  }

  void _onClear() {
    HapticFeedback.mediumImpact();
    setState(() {
      _expression = '';
      _liveResult = '';
    });
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    if (_expression.isEmpty) return;
    setState(() {
      _expression = _expression.substring(0, _expression.length - 1);
      _updateLiveResult();
    });
  }

  void _onEquals() {
    HapticFeedback.mediumImpact();
    final evaluated = MathEvaluator.evaluate(_expression);
    if (evaluated != null) {
      final formatted = MathEvaluator.formatResult(evaluated);
      setState(() {
        _expression = formatted;
        _liveResult = '';
      });
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void _onToggleSign() {
    HapticFeedback.lightImpact();
    if (_expression.isEmpty) {
      _expression = '-';
      return;
    }
    final evaluated = MathEvaluator.evaluate(_expression);
    if (evaluated != null) {
      final negated = -evaluated;
      setState(() {
        _expression = MathEvaluator.formatResult(negated);
        _updateLiveResult();
      });
    }
  }

  void _onReciprocal() {
    HapticFeedback.lightImpact();
    final evaluated = MathEvaluator.evaluate(_expression);
    if (evaluated != null && evaluated != 0) {
      final reciprocal = 1.0 / evaluated;
      setState(() {
        _expression = MathEvaluator.formatResult(reciprocal);
        _updateLiveResult();
      });
    }
  }

  void _updateLiveResult() {
    if (_expression.isEmpty || !MathEvaluator.hasOperator(_expression)) {
      _liveResult = '';
      return;
    }
    final evaluated = MathEvaluator.evaluate(_expression);
    if (evaluated != null) {
      _liveResult = MathEvaluator.formatResult(evaluated);
    } else {
      _liveResult = '';
    }
  }

  void _copyResult() {
    final toCopy = _liveResult.isNotEmpty ? _liveResult : _expression;
    if (toCopy.isEmpty) return;

    HapticFeedback.mediumImpact();
    Clipboard.setData(ClipboardData(text: toCopy));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "$toCopy" to clipboard'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final cardBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Calculator',
        showBackArrow: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 20),
            tooltip: 'Copy Result',
            onPressed: (_expression.isNotEmpty || _liveResult.isNotEmpty)
                ? _copyResult
                : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Mode Selector Pill
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MSizes.defaultSpace,
                vertical: 6,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ModePill(
                    label: 'Standard',
                    isSelected: !_isScientific,
                    isDark: isDark,
                    onTap: () => setState(() => _isScientific = false),
                  ),
                  const SizedBox(width: 8),
                  _ModePill(
                    label: 'Scientific (fx)',
                    isSelected: _isScientific,
                    isDark: isDark,
                    onTap: () => setState(() => _isScientific = true),
                  ),
                ],
              ),
            ),

            // Display Screen Card
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: MSizes.defaultSpace,
                  vertical: 6,
                ),
                padding: const EdgeInsets.all(MSizes.md),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Expression line
                    SingleChildScrollView(
                      reverse: true,
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        _expression.isEmpty ? '0' : _expression,
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: _expression.length > 18 ? 20 : 26,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? MColors.darkInkSecondary
                              : MColors.lightInkSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Live evaluated result line
                    if (_liveResult.isNotEmpty)
                      SingleChildScrollView(
                        reverse: true,
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          '= $_liveResult',
                          style: TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? MColors.darkInkPrimary
                                : MColors.lightInkPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Keypad
            Container(
              padding: const EdgeInsets.fromLTRB(
                MSizes.defaultSpace,
                8,
                MSizes.defaultSpace,
                16,
              ),
              child: Column(
                children: [
                  // Scientific Panel (Expandable)
                  if (_isScientific) ...[
                    Row(
                      children: [
                        _CalcKey(label: '√', onTap: () => _onInput('√')),
                        _CalcKey(label: 'x²', onTap: () => _onInput('^2')),
                        _CalcKey(label: 'xʸ', onTap: () => _onInput('^')),
                        _CalcKey(label: '1/x', onTap: _onReciprocal),
                        _CalcKey(label: 'π', onTap: () => _onInput('π')),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],

                  // Standard Row 1
                  Row(
                    children: [
                      _CalcKey(
                        label: 'C',
                        isDestructive: true,
                        onTap: _onClear,
                      ),
                      _CalcKey(label: '(', onTap: () => _onInput('(')),
                      _CalcKey(label: ')', onTap: () => _onInput(')')),
                      _CalcKey(label: '%', onTap: () => _onInput('%')),
                      _CalcKey(
                        icon: Icons.backspace_outlined,
                        onTap: _onBackspace,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Standard Row 2
                  Row(
                    children: [
                      _CalcKey(label: '7', onTap: () => _onInput('7')),
                      _CalcKey(label: '8', onTap: () => _onInput('8')),
                      _CalcKey(label: '9', onTap: () => _onInput('9')),
                      _CalcKey(
                        label: '÷',
                        isOperator: true,
                        onTap: () => _onInput(' ÷ '),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Standard Row 3
                  Row(
                    children: [
                      _CalcKey(label: '4', onTap: () => _onInput('4')),
                      _CalcKey(label: '5', onTap: () => _onInput('5')),
                      _CalcKey(label: '6', onTap: () => _onInput('6')),
                      _CalcKey(
                        label: '×',
                        isOperator: true,
                        onTap: () => _onInput(' × '),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Standard Row 4
                  Row(
                    children: [
                      _CalcKey(label: '1', onTap: () => _onInput('1')),
                      _CalcKey(label: '2', onTap: () => _onInput('2')),
                      _CalcKey(label: '3', onTap: () => _onInput('3')),
                      _CalcKey(
                        label: '−',
                        isOperator: true,
                        onTap: () => _onInput(' - '),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Standard Row 5
                  Row(
                    children: [
                      _CalcKey(label: '±', onTap: _onToggleSign),
                      _CalcKey(label: '0', onTap: () => _onInput('0')),
                      _CalcKey(label: '.', onTap: () => _onInput('.')),
                      _CalcKey(
                        label: '+',
                        isOperator: true,
                        onTap: () => _onInput(' + '),
                      ),
                      _CalcKey(
                        label: '=',
                        isPrimary: true,
                        onTap: _onEquals,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? MColors.primary.withValues(alpha: 0.16)
        : (isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle);
    final fg = isSelected
        ? MColors.primary
        : (isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? MColors.primary
                  : (isDark ? MColors.darkBorder : MColors.lightBorder),
              width: 0.8,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _CalcKey extends StatelessWidget {
  const _CalcKey({
    this.label,
    this.icon,
    required this.onTap,
    this.isPrimary = false,
    this.isOperator = false,
    this.isDestructive = false,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool isOperator;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    Color bg;
    Color fg;

    if (isPrimary) {
      bg = MColors.primary;
      fg = Colors.white;
    } else if (isDestructive) {
      bg = MColors.expenseRed.withValues(alpha: isDark ? 0.2 : 0.12);
      fg = MColors.expenseRed;
    } else if (isOperator) {
      bg = MColors.primary.withValues(alpha: isDark ? 0.18 : 0.10);
      fg = MColors.primary;
    } else {
      bg = isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
      fg = isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary;
    }

    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: isPrimary ? MColors.primary : borderColor,
              width: 0.8,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 48,
              alignment: Alignment.center,
              child: icon != null
                  ? Icon(icon, size: 18, color: fg)
                  : Text(
                      label!,
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: isOperator || isPrimary ? 18 : 17,
                        fontWeight: isPrimary || isOperator
                            ? FontWeight.bold
                            : FontWeight.w600,
                        color: fg,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
