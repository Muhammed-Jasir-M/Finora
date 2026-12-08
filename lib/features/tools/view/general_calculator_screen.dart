import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';
import 'package:finora/features/tools/widgets/calculator_keys.dart';
import 'package:finora/shared/widgets/appbar.dart';

class _CalcHistoryEntry {
  const _CalcHistoryEntry({
    required this.expression,
    required this.result,
  });

  final String expression;
  final String result;
}

class GeneralCalculatorScreen extends StatefulWidget {
  const GeneralCalculatorScreen({super.key});

  @override
  State<GeneralCalculatorScreen> createState() =>
      _GeneralCalculatorScreenState();
}

class _GeneralCalculatorScreenState extends State<GeneralCalculatorScreen> {
  String _expression = '';
  String _liveResult = '';
  String _lastCalculation = '';
  bool _isScientific = false;
  final List<_CalcHistoryEntry> _history = [];

  void _onInput(String char) {
    HapticFeedback.lightImpact();
    setState(() {
      final isArithmeticOp =
          char == ' + ' || char == ' - ' || char == ' × ' || char == ' ÷ ';

      // Case 1: Arithmetic operator input (+, -, ×, ÷)
      if (isArithmeticOp) {
        if (_expression.isEmpty) {
          if (char == ' - ') _expression = '-';
          return;
        }
        if (_expression == '-') return;
        if (_expression.endsWith(' ') && _expression.length >= 3) {
          // Replace trailing operator cleanly
          _expression =
              _expression.substring(0, _expression.length - 3) + char;
          _updateLiveResult();
          return;
        }
        _expression += char;
        _updateLiveResult();
        return;
      }

      // Case 2: Decimal point input
      if (char == '.') {
        if (_expression.isEmpty ||
            _expression.endsWith(' ') ||
            _expression.endsWith('(')) {
          _expression += '0.';
          _updateLiveResult();
          return;
        }
        final lastToken =
            _expression.split(RegExp(r'[\s\+\-\*\/×÷\(\)\^]')).last;
        if (lastToken.contains('.')) return; // Prevent double dot in same token
        _expression += '.';
        _updateLiveResult();
        return;
      }

      // Case 3: Leading zero replacement for digits 1-9
      if (_expression == '0' && RegExp(r'^[1-9]$').hasMatch(char)) {
        _expression = char;
        _updateLiveResult();
        return;
      }
      if (_expression == '0' && char == '0') {
        return;
      }

      // Case 4: Percentage guard
      if (char == '%') {
        if (_expression.isEmpty ||
            _expression.endsWith(' ') ||
            _expression.endsWith('(') ||
            _expression.endsWith('%')) {
          return;
        }
      }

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
      // Remove trailing operator padding cleanly if present
      if (_expression.endsWith(' ') && _expression.length >= 3) {
        _expression = _expression.substring(0, _expression.length - 3);
      } else {
        _expression = _expression.substring(0, _expression.length - 1);
      }
      _updateLiveResult();
    });
  }

  void _onEquals() {
    HapticFeedback.mediumImpact();
    if (_expression.isEmpty) return;
    final evaluated = MathEvaluator.evaluate(_expression);
    if (evaluated != null) {
      final formatted = MathEvaluator.formatResult(evaluated);
      setState(() {
        if (MathEvaluator.hasOperator(_expression) ||
            _expression.contains('√') ||
            _expression.contains('π') ||
            _expression.contains('e')) {
          _lastCalculation = '$_expression = $formatted';
          _history.insert(
            0,
            _CalcHistoryEntry(expression: _expression, result: formatted),
          );
          if (_history.length > 30) _history.removeLast();
        }
        _expression = formatted;
        _liveResult = '';
      });
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void _onToggleSign() {
    HapticFeedback.lightImpact();
    if (_expression.isEmpty || _expression == '0') {
      setState(() => _expression = '-');
      return;
    }
    if (_expression == '-') {
      setState(() => _expression = '');
      return;
    }

    // If expression ends with an operator (e.g. "802 - "), allow toggling unary minus for next number
    if (_expression.endsWith(' ')) {
      setState(() {
        _expression += '-';
        _updateLiveResult();
      });
      return;
    }

    if (_expression.endsWith(' -')) {
      setState(() {
        _expression = _expression.substring(0, _expression.length - 1);
        _updateLiveResult();
      });
      return;
    }

    // Find the last operand (number) at the end of the expression
    // Match optional negative sign followed by digits and optional dot
    final lastNumMatch = RegExp(r'(-?\d+(?:\.\d*)?)$').firstMatch(_expression);

    if (lastNumMatch != null) {
      final matchedStr = lastNumMatch.group(1)!;
      final startIdx = lastNumMatch.start;

      String replacement;
      if (matchedStr.startsWith('-')) {
        // Remove minus: e.g. -2 -> 2
        replacement = matchedStr.substring(1);
      } else {
        // Prepend minus to the operand: e.g. 2 -> -2
        replacement = '-$matchedStr';
      }

      setState(() {
        _expression = _expression.substring(0, startIdx) + replacement;
        _updateLiveResult();
      });
      return;
    }

    // Fallback: evaluate and negate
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
    if (_expression.isEmpty ||
        (!MathEvaluator.hasOperator(_expression) &&
            !_expression.contains('√') &&
            !_expression.contains('π') &&
            !_expression.contains('e'))) {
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
    MHelperFunctions.showSuccessSnackBar(
      context,
      title: 'Copied',
      message: 'Copied "$toCopy" to clipboard',
    );
  }

  void _showHistorySheet() {
    HapticFeedback.lightImpact();
    final isDark = MHelperFunctions.isDarkMode(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(top: 10, bottom: 6),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MSizes.md,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Calculation History',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_history.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                setState(() => _history.clear());
                                setSheetState(() {});
                              },
                              icon: const Icon(
                                Icons.delete_sweep_outlined,
                                size: 18,
                                color: MColors.expenseRed,
                              ),
                              label: const Text(
                                'Clear',
                                style: TextStyle(color: MColors.expenseRed),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (_history.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'No calculations yet. Tap = to save an entry.',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? MColors.darkInkSecondary
                                : MColors.lightInkSecondary,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _history.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: isDark
                                ? MColors.darkDivider
                                : MColors.lightDivider,
                          ),
                          itemBuilder: (_, index) {
                            final item = _history[index];
                            return ListTile(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _expression = item.result;
                                  _liveResult = '';
                                });
                                Navigator.pop(sheetCtx);
                              },
                              title: Text(
                                item.expression,
                                style: TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 14,
                                  color: isDark
                                      ? MColors.darkInkSecondary
                                      : MColors.lightInkSecondary,
                                ),
                              ),
                              trailing: Text(
                                '= ${item.result}',
                                style: const TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: MColors.primary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final displayBg = isDark ? MColors.cardDark : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Calculator',
        showBackArrow: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, size: 22),
            tooltip: 'History',
            onPressed: _showHistorySheet,
          ),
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
            // Fluid Borderless Display Slab (Google Calculator inspired)
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                decoration: BoxDecoration(
                  color: displayBg,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  border: Border(
                    bottom: BorderSide(color: borderColor, width: 0.8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Mode Toggle & Last Calculation Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CalcModeToggleChip(
                          isScientific: _isScientific,
                          isDark: isDark,
                          onToggle: () {
                            HapticFeedback.selectionClick();
                            setState(() => _isScientific = !_isScientific);
                          },
                        ),
                        if (_lastCalculation.isNotEmpty)
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                _lastCalculation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 13,
                                  color: isDark
                                      ? MColors.darkInkTertiary
                                      : MColors.lightInkTertiary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),

                    // Primary Expression Readout
                    SingleChildScrollView(
                      reverse: true,
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        _expression.isEmpty ? '0' : _expression,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: _expression.length > 16
                              ? 28
                              : (_expression.length > 11 ? 36 : 46),
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: _expression.isEmpty
                              ? (isDark
                                  ? MColors.darkInkTertiary
                                  : MColors.lightInkTertiary)
                              : (isDark
                                  ? MColors.darkInkPrimary
                                  : MColors.lightInkPrimary),
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Live Result Preview
                    SizedBox(
                      height: 36,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          child: _liveResult.isNotEmpty
                              ? SingleChildScrollView(
                                  key: ValueKey(_liveResult),
                                  reverse: true,
                                  scrollDirection: Axis.horizontal,
                                  child: Text(
                                    '= $_liveResult',
                                    style: const TextStyle(
                                      fontFamily: 'Lato',
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                      color: MColors.primary,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Expandable Scientific Strip (4-column aligned)
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: _isScientific
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CalcSciChipKey(
                                label: '√',
                                onTap: () => _onInput('√'),
                              ),
                              CalcSciChipKey(
                                label: 'x²',
                                onTap: () => _onInput('^2'),
                              ),
                              CalcSciChipKey(
                                label: 'xʸ',
                                onTap: () => _onInput('^'),
                              ),
                              CalcSciChipKey(
                                label: '1/x',
                                onTap: _onReciprocal,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              CalcSciChipKey(
                                label: '(',
                                onTap: () => _onInput('('),
                              ),
                              CalcSciChipKey(
                                label: ')',
                                onTap: () => _onInput(')'),
                              ),
                              CalcSciChipKey(
                                label: 'π',
                                onTap: () => _onInput('π'),
                              ),
                              CalcSciChipKey(
                                label: 'e',
                                onTap: () => _onInput('e'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Neo-Tactile 4-Column Keypad
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  children: [
                    // Row 1: AC, ±, %, ÷
                    Expanded(
                      child: Row(
                        children: [
                          CalcKey(
                            label: 'AC',
                            tier: CalcKeyTier.destructive,
                            onTap: _onClear,
                          ),
                          CalcKey(
                            label: '±',
                            tier: CalcKeyTier.function,
                            onTap: _onToggleSign,
                          ),
                          CalcKey(
                            label: '%',
                            tier: CalcKeyTier.function,
                            onTap: () => _onInput('%'),
                          ),
                          CalcKey(
                            label: '÷',
                            tier: CalcKeyTier.operator,
                            onTap: () => _onInput(' ÷ '),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Row 2: 7, 8, 9, ×
                    Expanded(
                      child: Row(
                        children: [
                          CalcKey(label: '7', onTap: () => _onInput('7')),
                          CalcKey(label: '8', onTap: () => _onInput('8')),
                          CalcKey(label: '9', onTap: () => _onInput('9')),
                          CalcKey(
                            label: '×',
                            tier: CalcKeyTier.operator,
                            onTap: () => _onInput(' × '),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Row 3: 4, 5, 6, -
                    Expanded(
                      child: Row(
                        children: [
                          CalcKey(label: '4', onTap: () => _onInput('4')),
                          CalcKey(label: '5', onTap: () => _onInput('5')),
                          CalcKey(label: '6', onTap: () => _onInput('6')),
                          CalcKey(
                            label: '−',
                            tier: CalcKeyTier.operator,
                            onTap: () => _onInput(' - '),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Row 4: 1, 2, 3, +
                    Expanded(
                      child: Row(
                        children: [
                          CalcKey(label: '1', onTap: () => _onInput('1')),
                          CalcKey(label: '2', onTap: () => _onInput('2')),
                          CalcKey(label: '3', onTap: () => _onInput('3')),
                          CalcKey(
                            label: '+',
                            tier: CalcKeyTier.operator,
                            onTap: () => _onInput(' + '),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Row 5: 0, ., ⌫, =
                    Expanded(
                      child: Row(
                        children: [
                          CalcKey(label: '0', onTap: () => _onInput('0')),
                          CalcKey(label: '.', onTap: () => _onInput('.')),
                          CalcKey(
                            icon: Icons.backspace_outlined,
                            tier: CalcKeyTier.function,
                            onTap: _onBackspace,
                          ),
                          CalcKey(
                            label: '=',
                            tier: CalcKeyTier.primary,
                            onTap: _onEquals,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

