import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/account_goal_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/account/account_model.dart';

/// Shows a styled modal bottom sheet to pick an account.
///
/// Returns:
/// - `AccountModel` when an account is chosen
/// - `'none'` when [allowNoneOption] is true and the user picks the none/all row
/// - `null` when dismissed
Future<Object?> showAccountPickerSheet({
  required BuildContext context,
  required List<AccountModel> accounts,
  Map<String, double> balances = const {},
  String? selectedAccountId,
  String? excludeAccountId,
  bool allowNoneOption = false,
  String noneLabel = 'All accounts',
  String title = 'Select Account',
}) {
  final filtered = excludeAccountId == null
      ? accounts
      : accounts.where((a) => a.id != excludeAccountId).toList();

  return showModalBottomSheet<Object?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = MHelperFunctions.isDarkMode(ctx);
      final symbol = CurrencyScope.of(ctx);
      final sheetBg = isDark ? MColors.cardDark : MColors.cardLight;
      final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
      final inkSecondary =
          isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

      return SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
          ),
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MSizes.md,
                  MSizes.md,
                  MSizes.md,
                  MSizes.sm,
                ),
                child: Row(
                  children: [
                    Text(
                      title,
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 0.8,
                color: isDark ? MColors.darkDivider : MColors.lightDivider,
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(MSizes.md),
                  children: [
                    if (allowNoneOption) ...[
                      _AccountPickerRow(
                        icon: Icons.all_inclusive_rounded,
                        accentColor: MColors.primary,
                        title: noneLabel,
                        subtitle: null,
                        balanceText: null,
                        isSelected: selectedAccountId == null,
                        onTap: () => Navigator.pop(ctx, 'none'),
                      ),
                      const SizedBox(height: MSizes.sm),
                    ],
                    ...filtered.map((account) {
                      final balance = balances[account.id];
                      final balanceText = balance == null
                          ? null
                          : (balance < 0
                              ? '-${MoneyFormat.amount(balance.abs(), symbol)}'
                              : MoneyFormat.amount(balance, symbol));
                      return Padding(
                        padding: const EdgeInsets.only(bottom: MSizes.sm),
                        child: _AccountPickerRow(
                          icon: AccountGoalIcons.accountIcon(
                            account.iconIndex,
                            account.type,
                          ),
                          accentColor: Color(account.color),
                          title: account.name,
                          subtitle: account.isDefault
                              ? '${account.type.label} • Default'
                              : account.type.label,
                          balanceText: balanceText,
                          balanceColor: (balance ?? 0) < 0
                              ? MColors.expenseRed
                              : inkSecondary,
                          isSelected: selectedAccountId == account.id,
                          onTap: () => Navigator.pop(ctx, account),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _AccountPickerRow extends StatelessWidget {
  const _AccountPickerRow({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.balanceText,
    this.balanceColor,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String? subtitle;
  final String? balanceText;
  final Color? balanceColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final borderColor = isSelected
        ? MColors.primary
        : (isDark
            ? MColors.outline.withValues(alpha: 0.18)
            : MColors.outline.withValues(alpha: 0.35));
    final bgColor = isSelected
        ? MColors.primary.withValues(alpha: isDark ? 0.14 : 0.08)
        : (isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle);

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
        side: BorderSide(color: borderColor, width: isSelected ? 1.4 : 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 19),
              ),
              const SizedBox(width: MSizes.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? MColors.darkInkSecondary
                                  : MColors.lightInkSecondary,
                              fontSize: 11.5,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              if (balanceText != null) ...[
                const SizedBox(width: MSizes.sm),
                Text(
                  balanceText!,
                  style: MoneyFormat.tabularStyle(
                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: balanceColor,
                        ),
                  ),
                ),
              ],
              if (isSelected) ...[
                const SizedBox(width: MSizes.sm),
                const Icon(
                  Icons.check_circle_rounded,
                  color: MColors.primary,
                  size: 18,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
