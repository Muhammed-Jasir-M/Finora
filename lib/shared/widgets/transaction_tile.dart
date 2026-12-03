import 'package:material_ui/material_ui.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';

class MTransactionTile extends StatelessWidget {
  const MTransactionTile({
    super.key,
    this.iconBgColor = Colors.yellow,
    this.iconColor = Colors.white,
    required this.icon,
    required this.title,
    this.amount = 0.0,
    this.time = '',
    this.note = '',
    this.noteMaxLines = 1,
    this.showPriceDate = true,
    this.bgColor,
    this.useCategoryTint = true,
    this.type,
    this.onTap,
    this.trailing,
  });

  final Color iconBgColor, iconColor;
  final IconData icon;
  final String title, time, note;
  final int? noteMaxLines;
  final double amount;
  final bool showPriceDate;
  final Color? bgColor;
  final bool useCategoryTint;
  final TransactionType? type;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final tileBg = bgColor ?? (isDark ? MColors.cardDark : MColors.cardLight);
    final subtitleColor = isDark ? const Color(0xFF9E9E9E) : MColors.darkerGrey;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              color: tileBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 0.8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (useCategoryTint)
                      Container(
                        width: 3.5,
                        color: iconBgColor,
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 12.0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: iconBgColor.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      icon,
                                      color: iconBgColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (note.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            note,
                                            maxLines: noteMaxLines,
                                            overflow: noteMaxLines == null
                                                ? TextOverflow.visible
                                                : TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: subtitleColor,
                                              fontWeight: FontWeight.w400,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (showPriceDate)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    type == TransactionType.transfer
                                        ? MoneyFormat.amount(amount, symbol)
                                        : MoneyFormat.signed(
                                            amount,
                                            symbol,
                                            isIncome:
                                                type == TransactionType.income,
                                          ),
                                    style: MoneyFormat.tabularStyle(
                                      TextStyle(
                                        fontSize: 14,
                                        color: type == TransactionType.transfer
                                            ? MColors.primary
                                            : (type == TransactionType.income
                                                ? MColors.incomeGreen
                                                : MColors.expenseRed),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (time.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      time,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: subtitleColor,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            else if (trailing != null)
                              trailing!,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
