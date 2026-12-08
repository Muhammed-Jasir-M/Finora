import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/export/monthly_report_service.dart';
import 'package:finora/core/notifications/notification_service.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/shared/widgets/sheet_header.dart';

typedef ClearDataSelection = ({
  bool clearTransactions,
  bool clearBudgets,
  bool clearCategories,
  bool clearRecurring,
  bool clearAccounts,
  bool clearGoals,
  bool clearDebts,
});

Future<ClearDataSelection?> showClearDataOptionsSheet(
  BuildContext context, {
  required int transactionCount,
  required int budgetCount,
  required int categoryCount,
  required int recurringCount,
  required int accountCount,
  required int goalCount,
  required int debtCount,
}) {
  var clearTransactions = false;
  var clearBudgets = false;
  var clearCategories = false;
  var clearRecurring = false;
  var clearAccounts = false;
  var clearGoals = false;
  var clearDebts = false;

  return showModalBottomSheet<ClearDataSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          final anySelected = clearTransactions ||
              clearBudgets ||
              clearCategories ||
              clearRecurring ||
              clearAccounts ||
              clearGoals ||
              clearDebts;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MSizes.defaultSpace,
                  vertical: MSizes.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MSheetHeader(
                      icon: Icons.delete_sweep_outlined,
                      title: 'Clear Data',
                      subtitle:
                          'Select the specific areas of data you wish to delete',
                      accentColor: MColors.expenseRed,
                    ),
                    const SizedBox(height: MSizes.sm),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CheckboxListTile(
                              value: clearTransactions,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Transactions & Receipts',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                  '$transactionCount transactions recorded'),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.receipt_long_outlined,
                                color: MColors.expenseRed,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(
                                    () => clearTransactions = val ?? false);
                              },
                            ),
                            CheckboxListTile(
                              value: clearAccounts,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Accounts',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '$accountCount accounts (resets to default Cash)',
                              ),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.account_balance_outlined,
                                color: MColors.primary,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(
                                    () => clearAccounts = val ?? false);
                              },
                            ),
                            CheckboxListTile(
                              value: clearGoals,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Savings Goals',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text('$goalCount savings goals'),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.savings_outlined,
                                color: MColors.incomeGreen,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(() => clearGoals = val ?? false);
                              },
                            ),
                            CheckboxListTile(
                              value: clearDebts,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Debts & Lending',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text('$debtCount debt records'),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.handshake_outlined,
                                color: Colors.orange,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(() => clearDebts = val ?? false);
                              },
                            ),
                            CheckboxListTile(
                              value: clearBudgets,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Budgets',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle:
                                  Text('$budgetCount monthly spending limits'),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.account_balance_wallet_outlined,
                                color: MColors.secondary,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(
                                    () => clearBudgets = val ?? false);
                              },
                            ),
                            CheckboxListTile(
                              value: clearRecurring,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Subscriptions & Bills',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle:
                                  Text('$recurringCount recurring schedules'),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.event_repeat_rounded,
                                color: MColors.primary,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(
                                    () => clearRecurring = val ?? false);
                              },
                            ),
                            CheckboxListTile(
                              value: clearCategories,
                              activeColor: MColors.expenseRed,
                              title: const Text(
                                'Categories',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text('$categoryCount custom categories'),
                              secondary: _SheetBadgeIcon(
                                icon: Icons.category_outlined,
                                color: Colors.purple,
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                setSheetState(
                                    () => clearCategories = val ?? false);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: MSizes.spaceBtwItems),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: MSizes.sm),
                        Expanded(
                          child: FilledButton(
                            onPressed: anySelected
                                ? () {
                                    HapticFeedback.lightImpact();
                                    Navigator.pop<ClearDataSelection>(ctx, (
                                      clearTransactions: clearTransactions,
                                      clearBudgets: clearBudgets,
                                      clearCategories: clearCategories,
                                      clearRecurring: clearRecurring,
                                      clearAccounts: clearAccounts,
                                      clearGoals: clearGoals,
                                      clearDebts: clearDebts,
                                    ));
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: MColors.expenseRed,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Clear Selected'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Future<int?> showAutoLockTimeoutSheet(
  BuildContext context, {
  required int currentSeconds,
}) {
  const options = [
    (
      label: 'Immediately',
      subtitle: 'Lock as soon as app is closed or switched',
      seconds: 0,
    ),
    (
      label: 'After 1 minute',
      subtitle: 'Grace period for quick switching (e.g. OTP, calc)',
      seconds: 60,
    ),
    (
      label: 'After 5 minutes',
      subtitle: 'Extended grace period',
      seconds: 300,
    ),
  ];

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final isDark = MHelperFunctions.isDarkMode(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.defaultSpace,
            vertical: MSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MSheetHeader(
                icon: Icons.lock_clock_outlined,
                title: 'Auto-lock delay',
                subtitle:
                    'Choose when the app should require PIN/biometrics after leaving',
              ),
              const SizedBox(height: MSizes.md),
              ...options.map((opt) {
                final isSelected = currentSeconds == opt.seconds;
                return Padding(
                  padding: const EdgeInsets.only(bottom: MSizes.sm),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? MColors.primary.withValues(alpha: 0.15)
                            : (isDark
                                ? MColors.darkSurfaceSubtle
                                : MColors.lightSurfaceSubtle),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.timer_outlined,
                        color: isSelected ? MColors.primary : Colors.grey,
                      ),
                    ),
                    title: Text(
                      opt.label,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? MColors.primary : null,
                      ),
                    ),
                    subtitle: Text(opt.subtitle),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: MColors.primary)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? MColors.primary
                            : (isDark
                                ? MColors.darkBorder
                                : MColors.lightBorder),
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.pop(ctx, opt.seconds);
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

Future<String?> showExportBackupOptionsSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final isDark = MHelperFunctions.isDarkMode(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.defaultSpace,
            vertical: MSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MSheetHeader(
                icon: Icons.backup_outlined,
                title: 'Export Backup',
                subtitle: 'Choose the backup format for your data',
                accentColor: MColors.incomeGreen,
              ),
              const SizedBox(height: MSizes.md),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MColors.incomeGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.folder_zip_outlined,
                      color: MColors.incomeGreen),
                ),
                title: const Text('Full Backup (ZIP)',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle:
                    const Text('Includes all data and saved receipt images'),
                trailing: const Icon(Icons.chevron_right),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? MColors.outline.withValues(alpha: 0.2)
                        : MColors.outline.withValues(alpha: 0.4),
                  ),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(ctx, 'zip');
                },
              ),
              const SizedBox(height: MSizes.sm),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.data_object_rounded,
                      color: MColors.primary),
                ),
                title: const Text('Data Only (JSON)',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle:
                    const Text('Lightweight JSON backup without receipt images'),
                trailing: const Icon(Icons.chevron_right),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? MColors.outline.withValues(alpha: 0.2)
                        : MColors.outline.withValues(alpha: 0.4),
                  ),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(ctx, 'json');
                },
              ),
              const SizedBox(height: MSizes.sm),
            ],
          ),
        ),
      );
    },
  );
}

Future<MonthlyReportFormat?> showMonthlyReportFormatSheet(
  BuildContext context, {
  required String monthTitle,
}) {
  return showModalBottomSheet<MonthlyReportFormat>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final isDark = MHelperFunctions.isDarkMode(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.defaultSpace,
            vertical: MSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MSheetHeader(
                icon: Icons.summarize_outlined,
                title: 'Export $monthTitle Report',
                subtitle: 'Choose the format for your monthly export',
              ),
              const SizedBox(height: MSizes.md),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.picture_as_pdf, color: Colors.red),
                ),
                title: const Text('PDF Document',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Formatted summary with category tables'),
                trailing: const Icon(Icons.chevron_right),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? MColors.outline.withValues(alpha: 0.2)
                        : MColors.outline.withValues(alpha: 0.4),
                  ),
                ),
                onTap: () => Navigator.pop(ctx, MonthlyReportFormat.pdf),
              ),
              const SizedBox(height: MSizes.sm),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.table_chart, color: Colors.green),
                ),
                title: const Text('CSV Spreadsheet',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Raw transactions for Excel or Sheets'),
                trailing: const Icon(Icons.chevron_right),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? MColors.outline.withValues(alpha: 0.2)
                        : MColors.outline.withValues(alpha: 0.4),
                  ),
                ),
                onTap: () => Navigator.pop(ctx, MonthlyReportFormat.csv),
              ),
              const SizedBox(height: MSizes.sm),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.folder_zip, color: MColors.primary),
                ),
                title: const Text('Both (PDF + CSV)',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Share both PDF summary and CSV data'),
                trailing: const Icon(Icons.chevron_right),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? MColors.outline.withValues(alpha: 0.2)
                        : MColors.outline.withValues(alpha: 0.4),
                  ),
                ),
                onTap: () => Navigator.pop(ctx, MonthlyReportFormat.both),
              ),
              const SizedBox(height: MSizes.sm),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetBadgeIcon extends StatelessWidget {
  const _SheetBadgeIcon({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

Future<int?> showReminderDaysBeforeSheet(
  BuildContext context, {
  required int currentDays,
}) {
  const options = [
    (
      days: 1,
      label: '1 day before',
      subtitle: 'Notify at 9:00 AM one day before due date',
    ),
    (
      days: 2,
      label: '2 days before',
      subtitle: 'Notify at 9:00 AM two days before due date',
    ),
  ];

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final isDark = MHelperFunctions.isDarkMode(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.defaultSpace,
            vertical: MSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MSheetHeader(
                icon: Icons.schedule_outlined,
                title: 'Remind me before due date',
                subtitle: 'Choose when bill and debt alerts are sent',
              ),
              const SizedBox(height: MSizes.md),
              ...options.map((opt) {
                final isSelected = currentDays == opt.days;
                return Padding(
                  padding: const EdgeInsets.only(bottom: MSizes.sm),
                  child: _ReminderOptionTile(
                    icon: Icons.notifications_active_outlined,
                    title: opt.label,
                    subtitle: opt.subtitle,
                    isSelected: isSelected,
                    isDark: isDark,
                    accentColor: MColors.primary,
                    onTap: () => Navigator.pop(ctx, opt.days),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

Future<BackupReminderFrequency?> showBackupReminderFrequencySheet(
  BuildContext context, {
  required BackupReminderFrequency currentFrequency,
}) {
  return showModalBottomSheet<BackupReminderFrequency>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final isDark = MHelperFunctions.isDarkMode(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.defaultSpace,
            vertical: MSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MSheetHeader(
                icon: Icons.event_repeat_outlined,
                title: 'Backup reminder schedule',
                subtitle: 'How often Finora reminds you to save a backup',
                accentColor: MColors.incomeGreen,
              ),
              const SizedBox(height: MSizes.md),
              ...BackupReminderFrequency.values.map((freq) {
                final subtitle = switch (freq) {
                  BackupReminderFrequency.off =>
                    'Do not show periodic backup reminders',
                  BackupReminderFrequency.weekly =>
                    'Remind every 7 days if no recent backup was saved',
                  BackupReminderFrequency.monthly =>
                    'Remind every 30 days if no recent backup was saved',
                };
                final icon = switch (freq) {
                  BackupReminderFrequency.off =>
                    Icons.notifications_off_outlined,
                  BackupReminderFrequency.weekly => Icons.date_range_outlined,
                  BackupReminderFrequency.monthly =>
                    Icons.calendar_month_outlined,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: MSizes.sm),
                  child: _ReminderOptionTile(
                    icon: icon,
                    title: freq.label,
                    subtitle: subtitle,
                    isSelected: currentFrequency == freq,
                    isDark: isDark,
                    accentColor: MColors.incomeGreen,
                    onTap: () => Navigator.pop(ctx, freq),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

class _ReminderOptionTile extends StatelessWidget {
  const _ReminderOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.isDark,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.15)
              : (isDark
                  ? MColors.darkSurfaceSubtle
                  : MColors.lightSurfaceSubtle),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isSelected ? accentColor : MColors.outline,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      subtitle: Text(subtitle),
      trailing:
          isSelected ? Icon(Icons.check_circle, color: accentColor) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? accentColor
              : (isDark ? MColors.darkBorder : MColors.lightBorder),
        ),
      ),
      onTap: onTap,
    );
  }
}
