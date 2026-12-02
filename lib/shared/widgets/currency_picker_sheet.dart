import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/currencies.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';

Future<String?> showCurrencyPickerSheet({
  required BuildContext context,
  required String currentSymbol,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _CurrencyPickerSheet(selectedSymbol: currentSymbol);
    },
  );
}

class _CurrencyPickerSheet extends StatelessWidget {
  const _CurrencyPickerSheet({required this.selectedSymbol});

  final String selectedSymbol;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context);
    final surface = isDark ? MColors.cardDark : MColors.cardLight;
    final border = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.60,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: border, width: 1.0),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: MSizes.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MSizes.md,
                MSizes.sm,
                MSizes.sm,
                MSizes.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Currency',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Choose your preferred display currency',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: MSizes.md,
                  vertical: MSizes.sm,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: MSizes.xs + 2,
                  crossAxisSpacing: MSizes.xs + 2,
                  mainAxisExtent: 50,
                ),
                itemCount: CurrencyOptions.all.length,
                itemBuilder: (context, index) {
                  final currency = CurrencyOptions.all[index];
                  final isSelected = currency.symbol == selectedSymbol;

                  return Material(
                    color: isSelected
                        ? MColors.primary.withValues(alpha: 0.12)
                        : (isDark
                            ? MColors.darkSurfaceSubtle
                            : MColors.lightSurfaceSubtle),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSelected ? MColors.primary : border,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(currency.symbol),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MSizes.sm,
                          vertical: MSizes.xs,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? MColors.primary.withValues(alpha: 0.2)
                                    : (isDark
                                        ? MColors.cardDark
                                        : MColors.cardLight),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isSelected ? MColors.primary : border,
                                  width: 1.0,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                currency.symbol,
                                style: MoneyFormat.tabularStyle(
                                  TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? MColors.primary
                                        : (isDark
                                            ? MColors.darkInkPrimary
                                            : MColors.lightInkPrimary),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: MSizes.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    currency.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '${currency.code} · ${currency.symbol}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: theme.textTheme.bodySmall?.color
                                          ?.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: MColors.primary,
                                size: 16,
                              ),
                          ],
                        ),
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
  }
}
