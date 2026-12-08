import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';

class MHomeAppbar extends StatelessWidget {
  const MHomeAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final displayName =
            state is SettingsLoaded ? state.settings.displayName : 'there';

        final todayLabel = DateFormat('EEE, d MMM').format(DateTime.now());

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.md,
            vertical: MSizes.sm + 2,
          ),
          decoration: BoxDecoration(
            color: isDark ? MColors.cardDark : MColors.cardLight,
            borderRadius: BorderRadius.circular(MSizes.borderRadiusXl),
            border: Border.all(
              color: isDark
                  ? MColors.darkBorder
                  : MColors.outline.withValues(alpha: 0.35),
              width: 1.0,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color
                                ?.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MSizes.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: MSizes.sm + 2,
                  vertical: MSizes.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? MColors.darkSurfaceSubtle
                      : MColors.lightSurfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? MColors.darkBorder : MColors.lightBorder,
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: MColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      todayLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? MColors.darkInkSecondary
                                : MColors.lightInkSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
