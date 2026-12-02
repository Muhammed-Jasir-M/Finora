import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/math_evaluator.dart';

/// A synchronized input component combining an editable numeric pill field,
/// precision `-` / `+` nudge steppers, and a custom tactile slider.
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
    this.step,
    this.headerAction,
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
  final double? step;
  final Widget? headerAction;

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

  void _nudge(int direction) {
    HapticFeedback.selectionClick();
    final stepSize = widget.step ??
        (widget.divisions != null && widget.divisions! > 0
            ? (widget.max - widget.min) / widget.divisions!
            : (widget.decimalPlaces > 0 ? 0.5 : 1.0));
    final next = (widget.value + (stepSize * direction)).clamp(
      widget.min,
      widget.max,
    );
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final cardBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final inputBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;

    final safeSliderValue = widget.value.clamp(widget.min, widget.max);

    return Container(
      padding: const EdgeInsets.fromLTRB(MSizes.md, 14, MSizes.md, 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Label + Inline Numeric Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.label,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? MColors.darkInkPrimary
                                  : MColors.lightInkPrimary,
                            ),
                          ),
                        ),
                        if (widget.headerAction != null) ...[
                          const SizedBox(width: 8),
                          widget.headerAction!,
                        ],
                      ],
                    ),
                    if (widget.trailingLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.trailingLabel!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? MColors.darkInkTertiary
                              : MColors.lightInkTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Compact Prominent Numeric Pill
              Container(
                constraints: const BoxConstraints(minWidth: 105, maxWidth: 155),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: MColors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: MColors.primary.withValues(alpha: 0.35),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.prefix != null) ...[
                      Text(
                        widget.prefix!,
                        style: const TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: MColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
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
                          textAlign: TextAlign.end,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? MColors.darkInkPrimary
                                : MColors.lightInkPrimary,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 4),
                          ),
                          onChanged: _onTextChanged,
                        ),
                      ),
                    ),
                    if (widget.suffix != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        widget.suffix!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: MColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Slider + Precision Stepper Nudges
          Row(
            children: [
              _NudgeButton(
                icon: Icons.remove_rounded,
                enabled: safeSliderValue > widget.min,
                bgColor: inputBg,
                borderColor: borderColor,
                onTap: () => _nudge(-1),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: MColors.primary,
                    inactiveTrackColor: isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : Colors.black.withValues(alpha: 0.08),
                    thumbColor: MColors.primary,
                    overlayColor: MColors.primary.withValues(alpha: 0.16),
                    trackHeight: 4.5,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8.5,
                      elevation: 2,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                  ),
                  child: Slider(
                    value: safeSliderValue,
                    min: widget.min,
                    max: widget.max,
                    divisions: widget.divisions,
                    onChanged: (val) {
                      HapticFeedback.selectionClick();
                      if (widget.step != null && widget.step! > 0) {
                        final stepped =
                            (val / widget.step!).round() * widget.step!;
                        widget.onChanged(stepped.clamp(widget.min, widget.max));
                      } else {
                        widget.onChanged(val);
                      }
                    },
                  ),
                ),
              ),
              _NudgeButton(
                icon: Icons.add_rounded,
                enabled: safeSliderValue < widget.max,
                bgColor: inputBg,
                borderColor: borderColor,
                onTap: () => _nudge(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NudgeButton extends StatelessWidget {
  const _NudgeButton({
    required this.icon,
    required this.enabled,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: borderColor, width: 0.7),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 16,
            color: enabled ? MColors.primary : Colors.grey.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}
