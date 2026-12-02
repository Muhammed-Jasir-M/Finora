import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';

/// A sleek, tactile operator bar for quick financial calculations in amount fields.
class MathOperatorBar extends StatelessWidget {
  const MathOperatorBar({
    super.key,
    required this.controller,
    this.onEvaluated,
  });

  final TextEditingController controller;
  final ValueChanged<double>? onEvaluated;

  void _insertText(String text) {
    HapticFeedback.lightImpact();
    final currentText = controller.text;
    final selection = controller.selection;

    if (selection.start >= 0 && selection.end >= 0) {
      final newText = currentText.replaceRange(
        selection.start,
        selection.end,
        text,
      );
      final newPosition = selection.start + text.length;
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newPosition),
      );
    } else {
      controller.text = currentText + text;
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
    }
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    final currentText = controller.text;
    if (currentText.isEmpty) return;

    final selection = controller.selection;
    if (selection.start > 0 && selection.start == selection.end) {
      final newText = currentText.replaceRange(
        selection.start - 1,
        selection.start,
        '',
      );
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start - 1),
      );
    } else if (selection.start >= 0 && selection.end > selection.start) {
      final newText = currentText.replaceRange(
        selection.start,
        selection.end,
        '',
      );
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start),
      );
    } else {
      controller.text = currentText.substring(0, currentText.length - 1);
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
    }
  }

  void _onEvaluate() {
    final result = MathEvaluator.evaluate(controller.text);
    if (result != null && result > 0) {
      HapticFeedback.mediumImpact();
      final formatted = MathEvaluator.formatResult(result);
      controller.text = formatted;
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
      onEvaluated?.call(result);
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? MColors.darkBorder : MColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _OpButton(label: '+', onTap: () => _insertText(' + ')),
          _OpButton(label: '−', onTap: () => _insertText(' - ')),
          _OpButton(label: '×', onTap: () => _insertText(' × ')),
          _OpButton(label: '÷', onTap: () => _insertText(' ÷ ')),
          _OpButton(label: '%', onTap: () => _insertText('%')),
          _OpButton(label: '(', onTap: () => _insertText('(')),
          _OpButton(label: ')', onTap: () => _insertText(')')),
          _OpButton(
            icon: Icons.backspace_outlined,
            onTap: _onBackspace,
          ),
          _OpButton(
            label: '=',
            isPrimary: true,
            onTap: _onEvaluate,
          ),
        ],
      ),
    );
  }
}

class _OpButton extends StatelessWidget {
  const _OpButton({
    this.label,
    this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    final bg = isPrimary
        ? MColors.primary
        : (isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04));

    final fg = isPrimary
        ? Colors.white
        : (isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: icon != null
              ? Icon(icon, size: 15, color: fg)
              : Text(
                  label!,
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
        ),
      ),
    );
  }
}
