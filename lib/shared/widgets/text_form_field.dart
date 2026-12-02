import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';

class MTextFormField extends StatelessWidget {
  const MTextFormField({
    super.key,
    this.controller,
    this.label,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onIconPressed,
    this.isOpened = false,
    this.fillColor,
    this.isDense = false,
    this.suffixWidget,
    this.onChanged,
    this.focusNode,
    this.textAlign = TextAlign.start,
    this.style,
    this.contentPadding,
    this.maxLines = 1,
    this.minLines,
    this.validator,
    this.autovalidateMode,
    this.prefixText,
    this.prefixWidget,
    this.isRequired = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController? controller;
  final String? label;
  final bool isRequired;
  final String hintText;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final Color? fillColor;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool readOnly, isOpened, isDense;
  final VoidCallback? onTap;
  final VoidCallback? onIconPressed;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final Widget? suffixWidget;
  final TextAlign textAlign;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;
  final int? maxLines;
  final int? minLines;
  final String? Function(String?)? validator;
  final AutovalidateMode? autovalidateMode;
  final String? prefixText;
  final Widget? prefixWidget;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final radius = isOpened
        ? const BorderRadius.vertical(top: Radius.circular(10))
        : BorderRadius.circular(10);

    final field = TextFormField(
      focusNode: focusNode,
      onTap: onTap,
      readOnly: readOnly,
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textAlignVertical: (maxLines ?? 1) > 1
          ? TextAlignVertical.top
          : TextAlignVertical.center,
      textAlign: textAlign,
      style: style,
      onChanged: onChanged,
      maxLines: maxLines,
      minLines: minLines,
      validator: validator,
      autovalidateMode: autovalidateMode,
      decoration: InputDecoration(
        hintText: hintText,
        isDense: isDense,
        contentPadding: contentPadding,
        prefixText: prefixText,
        prefix: prefixWidget,
        prefixIcon: prefixWidget == null && prefixText == null
            ? Icon(prefixIcon, size: 16, color: Colors.grey)
            : null,
        suffixIcon: suffixWidget ??
            (suffixIcon != null
                ? IconButton(
                    onPressed: onIconPressed,
                    icon: Icon(suffixIcon, size: 16, color: Colors.grey),
                  )
                : null),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: borderColor, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: borderColor, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: MColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: MColors.expenseRed, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: MColors.expenseRed, width: 1.5),
        ),
        filled: true,
        fillColor: fillColor ?? (isDark ? MColors.cardDark : MColors.cardLight),
      ),
    );

    if (label == null) return field;
    final displayLabel = isRequired ? '${label!} *' : label!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayLabel,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: MSizes.formLabelSize,
              ),
        ),
        const SizedBox(height: MSizes.sm),
        field,
      ],
    );
  }
}
