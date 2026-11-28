import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';

/// A synchronized input component combining an editable numeric text field with a tactile slider.
class CalculatorSliderInput extends StatefulWidget {
  const CalculatorSliderInput({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.prefix,
    this.suffix,
    this.decimalPlaces = 0,
    this.trailingLabel,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int? divisions;
  final String? prefix;
  final String? suffix;
  final int decimalPlaces;
  final String? trailingLabel;

  @override
  State<CalculatorSliderInput> createState() => _CalculatorSliderInputState();
}

class _CalculatorSliderInputState extends State<CalculatorSliderInput> {
  late final TextEditingController _controller;
  bool _isEditingText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatValue(widget.value));
  }

  @override
  void didUpdateWidget(covariant CalculatorSliderInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_isEditingText) {
      final formatted = _formatValue(widget.value);
      if (_controller.text != formatted) {
        _controller.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatValue(double val) {
    if (widget.decimalPlaces > 0) {
      return val.toStringAsFixed(widget.decimalPlaces);
    }
    return val.round().toString();
  }

  void _onTextChanged(String text) {
    final parsed = MathEvaluator.evaluate(text.trim()) ??
        double.tryParse(text.replaceAll(',', '').trim());
    if (parsed != null && parsed >= 0) {
      widget.onChanged(parsed.clamp(widget.min, widget.max));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final cardBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    final safeSliderValue = widget.value.clamp(widget.min, widget.max);

    return Container(
      padding: const EdgeInsets.fromLTRB(MSizes.md, 12, MSizes.md, 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Label & Trailing helper
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? MColors.darkInkSecondary
                      : MColors.lightInkSecondary,
                ),
              ),
              if (widget.trailingLabel != null)
                Text(
                  widget.trailingLabel!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? MColors.darkInkTertiary
                        : MColors.lightInkTertiary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Numeric Text Input Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? MColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: borderColor.withValues(alpha: 0.6),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                if (widget.prefix != null) ...[
                  Text(
                    widget.prefix!,
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? MColors.darkInkSecondary
                          : MColors.lightInkSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      _isEditingText = hasFocus;
                      if (!hasFocus) {
                        _controller.text = _formatValue(widget.value);
                      }
                    },
                    child: TextField(
                      controller: _controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 6),
                      ),
                      onChanged: _onTextChanged,
                    ),
                  ),
                ),
                if (widget.suffix != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    widget.suffix!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? MColors.darkInkSecondary
                          : MColors.lightInkSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: MColors.primary,
              inactiveTrackColor: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.08),
              thumbColor: MColors.primary,
              overlayColor: MColors.primary.withValues(alpha: 0.15),
              trackHeight: 3.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: safeSliderValue,
              min: widget.min,
              max: widget.max,
              divisions: widget.divisions,
              onChanged: (val) {
                HapticFeedback.selectionClick();
                widget.onChanged(val);
              },
            ),
          ),
        ],
      ),
    );
  }
}
