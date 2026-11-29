import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:finora/core/backup/backup_service.dart';
import 'package:finora/core/constants/currencies.dart';
import 'package:finora/core/export/csv_export_service.dart';
import 'package:finora/core/export/monthly_report_service.dart';
import 'package:finora/core/security/lock_service.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/settings/app_settings.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/budgets/view/manage_budgets_screen.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/debts/view/manage_debts_screen.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/recurring/view/manage_recurring_screen.dart';
import 'package:finora/features/security/view/pin_entry_sheet.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/features/settings/view/manage_categories_screen.dart';
import 'package:finora/features/tools/view/financial_tools_screen.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/data/seed/sample_data_seeder.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/currency_picker_sheet.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/month_picker_sheet.dart';
import 'package:finora/shared/widgets/text_form_field.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  String? _loadedName;
  bool _isEditingName = false;
  bool _isBackupBusy = false;
  bool _isExportBusy = false;
  bool _isReportBusy = false;
  bool? _biometricAvailable;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadBiometricAvailability();
  }

  Future<void> _loadBiometricAvailability() async {
    final repository = context.read<SettingsBloc>().repository;
    try {
      final available = await repository.lockService.canUseBiometrics();
      if (!mounted) return;
      setState(() => _biometricAvailable = available);
    } catch (_) {
      if (!mounted) return;
      setState(() => _biometricAvailable = false);
    }
  }

  void _syncNameField(String userName) {
    if (_loadedName != userName) {
      _loadedName = userName;
      _nameController.text = userName;
    }
  }

  Future<void> _saveName() async {
    context.read<SettingsBloc>().add(UpdateUserName(_nameController.text));
    setState(() => _isEditingName = false);
    MHelperFunctions.showSnackBar(
      context: context,
      title: 'Saved',
      message: 'Your name was updated',
      bgColor: Colors.green,
      icon: Icons.check_circle,
    );
  }

  Future<void> _showClearDataSheet() async {
    final transactionRepo = context.read<TransactionBloc>().repository;
    final budgetRepo = context.read<BudgetBloc>().repository;
    final categoryRepo = context.read<CategoryBloc>().repository;
    final recurringRepo = context.read<RecurringBloc>().repository;

    final transactionCount = (await transactionRepo.getAll()).length;
    final budgetCount = (await budgetRepo.getAll()).length;
    final categoryCount = (await categoryRepo.getAll()).length;
    final recurringCount = (await recurringRepo.getRecurring()).length;

    if (!mounted) return;

    var clearTransactions = false;
    var clearBudgets = false;
    var clearCategories = false;
    var clearRecurring = false;

    final shouldProceed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final anySelected = clearTransactions ||
                clearBudgets ||
                clearCategories ||
                clearRecurring;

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
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: MSizes.md),
                    Text(
                      'Clear Data',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select the specific areas of data you wish to delete',
                      style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                            color: Theme.of(ctx)
                                .textTheme
                                .bodySmall
                                ?.color
                                ?.withValues(alpha: 0.7),
                          ),
                    ),
                    const SizedBox(height: MSizes.md),

                    // Transactions checkbox tile
                    CheckboxListTile(
                      value: clearTransactions,
                      activeColor: MColors.expenseRed,
                      title: const Text('Transactions & Receipts',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('$transactionCount transactions recorded'),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MColors.expenseRed.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.receipt_long_outlined,
                            color: MColors.expenseRed, size: 20),
                      ),
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() => clearTransactions = val ?? false);
                      },
                    ),

                    // Budgets checkbox tile
                    CheckboxListTile(
                      value: clearBudgets,
                      activeColor: MColors.expenseRed,
                      title: const Text('Budgets',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('$budgetCount monthly spending limits'),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MColors.secondary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.account_balance_wallet_outlined,
                            color: MColors.secondary, size: 20),
                      ),
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() => clearBudgets = val ?? false);
                      },
                    ),

                    // Subscriptions checkbox tile
                    CheckboxListTile(
                      value: clearRecurring,
                      activeColor: MColors.expenseRed,
                      title: const Text('Subscriptions & Bills',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('$recurringCount recurring schedules'),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.event_repeat_rounded,
                            color: MColors.primary, size: 20),
                      ),
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() => clearRecurring = val ?? false);
                      },
                    ),

                    // Categories checkbox tile
                    CheckboxListTile(
                      value: clearCategories,
                      activeColor: MColors.expenseRed,
                      title: const Text('Categories',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('$categoryCount custom categories'),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.category_outlined,
                            color: Colors.purple, size: 20),
                      ),
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setSheetState(() => clearCategories = val ?? false);
                      },
                    ),

                    const SizedBox(height: MSizes.spaceBtwItems),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx, false),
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
                                    Navigator.pop(ctx, true);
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
            );
          },
        );
      },
    );

    if (shouldProceed != true || !mounted) return;

    final confirmed = await _confirmAction(
      title: 'Confirm deletion?',
      message:
          'This will permanently delete the selected data. This action cannot be undone.',
      confirmLabel: 'Delete Now',
      isDestructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !mounted) return;

    final transactionBloc = context.read<TransactionBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final recurringBloc = context.read<RecurringBloc>();
    final categoryBloc = context.read<CategoryBloc>();

    final clearedNames = <String>[];

    if (clearTransactions) {
      await ReceiptStorage().clearAll();
      await transactionBloc.repository.clearAll();
      transactionBloc.add(LoadTransaction());
      clearedNames.add('Transactions');
    }

    if (clearBudgets) {
      await budgetBloc.repository.clearAll();
      budgetBloc.add(LoadBudgets());
      clearedNames.add('Budgets');
    }

    if (clearRecurring) {
      await recurringBloc.repository.clearAll();
      recurringBloc.add(LoadRecurring());
      clearedNames.add('Subscriptions');
    }

    if (clearCategories) {
      await categoryBloc.repository.clearAll();
      categoryBloc.add(LoadCategories());
      clearedNames.add('Categories');
    }

    if (!mounted) return;
    MHelperFunctions.showSnackBar(
      context: context,
      title: 'Cleared',
      message: '${clearedNames.join(', ')} removed successfully',
      bgColor: Colors.green,
      icon: Icons.check_circle,
    );
  }

  BackupService _backupService() {
    return BackupService(
      transactionRepository: context.read<TransactionBloc>().repository,
      categoryRepository: context.read<CategoryBloc>().repository,
      budgetRepository: context.read<BudgetBloc>().repository,
      settingsRepository: context.read<SettingsBloc>().repository,
      debtRepository: context.read<DebtBloc>().repository,
    );
  }

  CsvExportService _csvExportService() {
    return CsvExportService(
      transactionRepository: context.read<TransactionBloc>().repository,
    );
  }

  MonthlyReportService _monthlyReportService() {
    return MonthlyReportService(
      transactionRepository: context.read<TransactionBloc>().repository,
    );
  }

  Future<void> _exportCsv(AppSettings settings) async {
    setState(() => _isExportBusy = true);
    try {
      await _csvExportService().exportAndShare(
        currencySymbol: settings.currencySymbol,
      );
      if (!mounted) return;
      MHelperFunctions.showSuccessSnackBar(
        context,
        title: 'Export ready',
        message: 'Choose where to save or share your CSV file',
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Export failed',
        message: e.toString(),
      );
    } finally {
      if (mounted) setState(() => _isExportBusy = false);
    }
  }

  Future<DateTime?> _pickReportMonth() {
    return showMonthPickerSheet(context: context);
  }

  Future<MonthlyReportFormat?> _pickReportFormat(DateTime month) async {
    final title = DateFormat('MMMM yyyy').format(month);
    return showModalBottomSheet<MonthlyReportFormat>(
      context: context,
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
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: MSizes.md),
                Text(
                  'Export $title Report',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose the format for your monthly export',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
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
                  subtitle:
                      const Text('Formatted summary with category tables'),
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

  Future<void> _exportMonthlyReport(AppSettings settings) async {
    final month = await _pickReportMonth();
    if (month == null || !mounted) return;

    final format = await _pickReportFormat(month);
    if (format == null || !mounted) return;

    setState(() => _isReportBusy = true);
    try {
      await _monthlyReportService().exportMonthAndShare(
        month: month,
        currencySymbol: settings.currencySymbol,
        format: format,
      );
      if (!mounted) return;
      final formatName = switch (format) {
        MonthlyReportFormat.pdf => 'PDF',
        MonthlyReportFormat.csv => 'CSV',
        MonthlyReportFormat.both => 'CSV and PDF',
      };
      MHelperFunctions.showSuccessSnackBar(
        context,
        title: 'Report ready',
        message: '$formatName for ${DateFormat('MMMM yyyy').format(month)}',
      );
    } on MonthlyReportException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Report failed',
        message: e.message,
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Report failed',
        message: e.toString(),
      );
    } finally {
      if (mounted) setState(() => _isReportBusy = false);
    }
  }

  Future<void> _onLockToggle(bool enabled, AppSettings settings) async {
    final repository = context.read<SettingsBloc>().repository;
    final settingsBloc = context.read<SettingsBloc>();

    try {
      if (enabled) {
        final hasPin = await repository.hasPin();
        if (!hasPin && mounted) {
          final created = await PinEntrySheet.show(
            context: context,
            mode: PinEntryMode.setup,
            onCompleted: (pin) async {
              await repository.setPin(pin);
            },
          );
          if (created != true || !mounted) return;
        }
        settingsBloc.add(UpdateLockEnabled(true));
        await _loadBiometricAvailability();
        if (!mounted) return;
        MHelperFunctions.showSuccessSnackBar(
          context,
          title: 'App lock enabled',
          message: 'You will need your PIN when reopening the app',
        );
        return;
      }

      final verified = await PinEntrySheet.show(
        context: context,
        mode: PinEntryMode.verifyToDisable,
        verifyPin: repository.verifyPin,
        onCompleted: (_) async {
          await repository.clearPin();
          settingsBloc.add(UpdateLockEnabled(false));
        },
      );
      if (verified != true || !mounted) return;
      MHelperFunctions.showSuccessSnackBar(
        context,
        title: 'App lock disabled',
      );
    } on LockException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'App lock unavailable',
        message: e.message,
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'App lock failed',
        message: e.toString(),
      );
    }
  }

  Future<void> _onBiometricToggle(bool enabled, AppSettings settings) async {
    if (!settings.lockEnabled) return;

    final repository = context.read<SettingsBloc>().repository;
    final settingsBloc = context.read<SettingsBloc>();

    try {
      if (enabled) {
        final available = await repository.lockService.canUseBiometrics();
        if (!available) {
          if (!mounted) return;
          MHelperFunctions.showErrorSnackBar(
            context,
            title: 'Biometrics unavailable',
            message:
                'Add a fingerprint or face unlock in your device settings first',
          );
          return;
        }

        final authenticated =
            await repository.lockService.authenticateWithBiometrics(
          reason: 'Confirm biometrics to enable app unlock',
        );
        if (!authenticated || !mounted) return;

        settingsBloc.add(UpdateUseBiometric(true));
        MHelperFunctions.showSuccessSnackBar(
          context,
          title: 'Biometric unlock enabled',
        );
        return;
      }

      settingsBloc.add(UpdateUseBiometric(false));
      if (!mounted) return;
      MHelperFunctions.showSuccessSnackBar(
        context,
        title: 'Biometric unlock disabled',
      );
    } on LockException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Biometric unlock failed',
        message: e.message,
      );
    }
  }

  String _biometricSubtitle(AppSettings settings) {
    if (!settings.lockEnabled) {
      return 'Enable app lock first';
    }
    if (_biometricAvailable == null) {
      return 'Checking fingerprint support...';
    }
    if (_biometricAvailable == false) {
      return 'Set up fingerprint or face unlock in device settings';
    }
    return 'Use fingerprint or face unlock';
  }

  Future<void> _changePin(AppSettings settings) async {
    if (!settings.lockEnabled) return;

    final repository = context.read<SettingsBloc>().repository;
    final verified = await PinEntrySheet.show(
      context: context,
      mode: PinEntryMode.verifyCurrent,
      verifyPin: repository.verifyPin,
      onCompleted: (_) async {},
    );
    if (verified != true || !mounted) return;

    final changed = await PinEntrySheet.show(
      context: context,
      mode: PinEntryMode.setup,
      onCompleted: (pin) async {
        await repository.setPin(pin);
      },
    );
    if (changed != true || !mounted) return;

    MHelperFunctions.showSuccessSnackBar(
      context,
      title: 'PIN updated',
    );
  }

  String _autoLockSubtitle(int seconds) {
    return switch (seconds) {
      60 => 'After 1 minute',
      300 => 'After 5 minutes',
      _ => 'Immediately',
    };
  }

  Future<void> _pickAutoLockTimeout(AppSettings settings) async {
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

    await showModalBottomSheet<void>(
      context: context,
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
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: MSizes.md),
                Text(
                  'Auto-lock delay',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose when the app should require PIN/biometrics after leaving',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
                ),
                const SizedBox(height: MSizes.md),
                ...options.map((opt) {
                  final isSelected =
                      settings.autoLockTimeoutSeconds == opt.seconds;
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
                          ? const Icon(Icons.check_circle,
                              color: MColors.primary)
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
                        context
                            .read<SettingsBloc>()
                            .add(UpdateAutoLockTimeout(opt.seconds));
                        Navigator.pop(ctx);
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

  Future<void> _exportBackup() async {
    setState(() => _isBackupBusy = true);
    try {
      await _backupService().exportAndShare();
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Backup ready',
        message: 'Choose where to save or share your backup file',
        bgColor: Colors.green,
        icon: Icons.check_circle,
      );
    } on BackupException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Export failed',
        message: e.message,
        bgColor: Colors.red,
        icon: Icons.error,
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Export failed',
        message: e.toString(),
        bgColor: Colors.red,
        icon: Icons.error,
      );
    } finally {
      if (mounted) setState(() => _isBackupBusy = false);
    }
  }

  Future<void> _exportJsonBackup() async {
    setState(() => _isBackupBusy = true);
    try {
      await _backupService().exportJsonAndShare();
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'JSON backup ready',
        message: 'Choose where to save or share your JSON data file',
        bgColor: Colors.green,
        icon: Icons.check_circle,
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Export failed',
        message: e.toString(),
        bgColor: Colors.red,
        icon: Icons.error,
      );
    } finally {
      if (mounted) setState(() => _isBackupBusy = false);
    }
  }

  Future<void> _showExportBackupOptions() async {
    final format = await showModalBottomSheet<String>(
      context: context,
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
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: MSizes.md),
                Text(
                  'Export Backup',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose the backup format for your data',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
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
                  subtitle: const Text(
                      'Lightweight JSON backup without receipt images'),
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

    if (format == 'zip') {
      _exportBackup();
    } else if (format == 'json') {
      _exportJsonBackup();
    }
  }

  Future<void> _restoreBackup() async {
    final confirmed = await _confirmAction(
      title: 'Restore backup?',
      message:
          'This will replace all transactions, categories, budgets, settings, and photos with the backup file.',
      confirmLabel: 'Continue',
      isDestructive: true,
      icon: Icons.restore_outlined,
    );
    if (!confirmed || !mounted) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'json'],
    );
    if (!mounted) return;
    if (result == null || result.files.single.path == null) return;

    final backupService = _backupService();
    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    final debtBloc = context.read<DebtBloc>();

    setState(() => _isBackupBusy = true);
    try {
      await backupService.restoreFromFile(result.files.single.path!);

      transactionBloc.add(LoadTransaction());
      categoryBloc.add(LoadCategories());
      budgetBloc.add(LoadBudgets());
      settingsBloc.add(LoadSettings());
      debtBloc.add(LoadDebts());

      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Restore complete',
        message: 'Your data was restored from the backup file',
        bgColor: Colors.green,
        icon: Icons.check_circle,
      );
    } on BackupException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Restore failed',
        message: e.message,
        bgColor: Colors.red,
        icon: Icons.error,
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Restore failed',
        message: e.toString(),
        bgColor: Colors.red,
        icon: Icons.error,
      );
    } finally {
      if (mounted) setState(() => _isBackupBusy = false);
    }
  }

  Future<void> _resetAllData() async {
    final confirmed = await _confirmAction(
      title: 'Reset all data?',
      message:
          'This will delete all transactions, categories, budgets, photos, and reset your profile, theme, and currency. This cannot be undone.',
      confirmLabel: 'Reset',
      isDestructive: true,
      icon: Icons.delete_forever_outlined,
    );
    if (!confirmed || !mounted) return;

    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final recurringBloc = context.read<RecurringBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    final debtBloc = context.read<DebtBloc>();
    await ReceiptStorage().clearAll();
    await transactionBloc.repository.clearAll();
    await categoryBloc.repository.clearAll();
    await budgetBloc.repository.clearAll();
    await recurringBloc.repository.clearAll();
    await debtBloc.repository.clearAll();
    await settingsBloc.repository.resetToDefaults();
    transactionBloc.add(LoadTransaction());
    categoryBloc.add(LoadCategories());
    budgetBloc.add(LoadBudgets());
    recurringBloc.add(LoadRecurring());
    debtBloc.add(LoadDebts());
    settingsBloc.add(LoadSettings());
    setState(() {
      _isEditingName = false;
      _loadedName = null;
    });

    if (!mounted) return;
    MHelperFunctions.showSnackBar(
      context: context,
      title: 'Reset complete',
      message: 'All app data and settings were restored to defaults',
      bgColor: Colors.green,
      icon: Icons.check_circle,
    );
  }

  Future<void> _loadSampleData() async {
    final confirmed = await _confirmAction(
      title: 'Load sample data?',
      message:
          'This will clear all current transactions, categories, and budgets, and load sample data to test the app features or take screenshots.',
      confirmLabel: 'Load Data',
      isDestructive: false,
      icon: Icons.playlist_add_check_outlined,
    );
    if (!confirmed || !mounted) return;

    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final recurringBloc = context.read<RecurringBloc>();
    final debtBloc = context.read<DebtBloc>();

    try {
      await SampleDataSeeder.seedSampleData(
        categoryRepository: categoryBloc.repository,
        budgetRepository: budgetBloc.repository,
        transactionRepository: transactionBloc.repository,
        recurringRepository: recurringBloc.repository,
        debtRepository: debtBloc.repository,
      );

      transactionBloc.add(LoadTransaction());
      categoryBloc.add(LoadCategories());
      budgetBloc.add(LoadBudgets());
      recurringBloc.add(LoadRecurring());
      debtBloc.add(LoadDebts());

      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Loaded',
        message: 'Sample data loaded successfully',
        bgColor: Colors.green,
        icon: Icons.check_circle,
      );
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Error',
        message: 'Failed to load sample data: ${e.toString()}',
        bgColor: Colors.red,
        icon: Icons.error,
      );
    }
  }

  Future<bool> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
    bool isDestructive = false,
    IconData? icon,
  }) {
    return MConfirmDialog.show(
      context: context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      isDestructive: isDestructive,
      icon: icon,
    );
  }

  void _cancelNameEdit(String savedName) {
    _nameController.text = savedName;
    setState(() => _isEditingName = false);
  }

  Future<void> _sendFeedback() async {
    final String email = 'jasirmm307@gmail.com';
    final String subject =
        Uri.encodeComponent('Finora App Feedback (v${AppBranding.version})');
    final String body =
        Uri.encodeComponent('Here is my feedback for Finora:\n\n');
    final Uri emailLaunchUri =
        Uri.parse('mailto:$email?subject=$subject&body=$body');

    try {
      final success = await launchUrl(
        emailLaunchUri,
        mode: LaunchMode.externalApplication,
      );
      if (!success) {
        if (!mounted) return;
        MHelperFunctions.showErrorSnackBar(
          context,
          title: 'Could not send email',
          message:
              'Please email your feedback directly to jasirmm307@gmail.com',
        );
      }
    } catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Error opening email',
        message:
            'No email client configured. Please email jasirmm307@gmail.com',
      );
    }
  }

  Widget _buildProfileSection(AppSettings settings) {
    final hasSavedName = settings.userName.trim().isNotEmpty;
    final showEditor = !hasSavedName || _isEditingName;

    if (showEditor) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MTextFormField(
            controller: _nameController,
            label: 'Name',
            hintText: 'Enter your name',
            prefixIcon: Icons.person_outline,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: MSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (hasSavedName) ...[
                TextButton(
                  onPressed: () => _cancelNameEdit(settings.userName),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: MSizes.sm),
              ],
              FilledButton(
                onPressed: _nameController.text.trim().isEmpty ||
                        _nameController.text.trim() == settings.userName
                    ? null
                    : _saveName,
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _isEditingName = true),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4.0,
            vertical: 4.0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Name',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color
                                ?.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      settings.userName.trim(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _isEditingName = true),
                tooltip: 'Edit name',
                icon: const Icon(
                  Icons.edit_outlined,
                  color: MColors.secondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCurrencyPicker(String currentSymbol) async {
    final selected = await showCurrencyPickerSheet(
      context: context,
      currentSymbol: currentSymbol,
    );
    if (selected != null && mounted) {
      context.read<SettingsBloc>().add(UpdateCurrencySymbol(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(context, title: 'Settings'),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is SettingsLoading || state is SettingsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SettingsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(MSizes.defaultSpace),
                child: MEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load settings',
                  subtitle: state.message,
                  actionLabel: 'Try again',
                  onAction: () {
                    context.read<SettingsBloc>().add(LoadSettings());
                  },
                ),
              ),
            );
          }

          final settings = (state as SettingsLoaded).settings;
          final isDark = MHelperFunctions.isDarkMode(context);
          _syncNameField(settings.userName);

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              MSizes.defaultSpace,
              MSizes.sm,
              MSizes.defaultSpace,
              MSizes.lg,
            ),
            children: [
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Profile',
                child: _buildProfileSection(settings),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Appearance',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Theme',
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                    ),
                    const SizedBox(height: MSizes.sm),
                    SegmentedButton<ThemeMode>(
                      style: ButtonStyle(
                        side: WidgetStatePropertyAll(
                          BorderSide(
                            color: isDark
                                ? MColors.outline.withValues(alpha: 0.30)
                                : MColors.outline.withValues(alpha: 0.45),
                            width: 1.2,
                          ),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        backgroundColor:
                            WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return MColors.primary.withValues(alpha: 0.18);
                          }
                          return Colors.transparent;
                        }),
                      ),
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: const Text('System'),
                          icon: Icon(Icons.brightness_auto,
                              color: MColors.primary),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: const Text('Light'),
                          icon:
                              Icon(Icons.light_mode, color: MColors.secondary),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: const Text('Dark'),
                          icon: const Icon(Icons.dark_mode,
                              color: Color(0xFF6366F1)),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (selection) {
                        context
                            .read<SettingsBloc>()
                            .add(UpdateThemeMode(selection.first));
                      },
                    ),
                    const SizedBox(height: 10),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.currency_exchange,
                      title: 'Currency',
                      subtitle:
                          '${CurrencyOptions.find(settings.currencySymbol).name} (${settings.currencySymbol} · ${CurrencyOptions.find(settings.currencySymbol).code})',
                      iconColor: MColors.primary,
                      onTap: () => _openCurrencyPicker(settings.currencySymbol),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Manage',
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.category_outlined,
                      title: 'Categories',
                      iconColor: MColors.secondary,
                      subtitle:
                          'Add, edit, or delete income and expense categories',
                      onTap: () {
                        MHelperFunctions.navigateToScreen(
                          context,
                          const ManageCategoriesScreen(),
                        );
                      },
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Budgets',
                      iconColor: MColors.secondary,
                      subtitle:
                          'Set monthly limits for expenses and categories',
                      onTap: () {
                        MHelperFunctions.navigateToScreen(
                          context,
                          const ManageBudgetsScreen(),
                        );
                      },
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.event_repeat_rounded,
                      title: 'Subscriptions & bills',
                      iconColor: MColors.secondary,
                      subtitle:
                          'Track recurring bills, streaming, and subscriptions',
                      onTap: () {
                        MHelperFunctions.navigateToScreen(
                          context,
                          const ManageRecurringScreen(),
                        );
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.people_outline_rounded,
                      title: 'Debts & Borrowing',
                      iconColor: MColors.primary,
                      subtitle: 'Track who owes you and whom you owe',
                      onTap: () {
                        MHelperFunctions.navigateToScreen(
                          context,
                          const ManageDebtsScreen(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Tools',
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.calculate_outlined,
                      title: 'Financial planning tools',
                      iconColor: MColors.primary,
                      subtitle:
                          'EMI, SIP, Compound Interest & Savings Goal calculators',
                      onTap: () {
                        HapticFeedback.lightImpact();
                        MHelperFunctions.navigateToScreen(
                          context,
                          const FinancialToolsScreen(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Security',
                child: Column(
                  children: [
                    _SettingsSwitchTile(
                      icon: Icons.lock_outline,
                      title: 'App lock',
                      iconColor: const Color(0xFF6366F1),
                      subtitle: settings.lockEnabled
                          ? 'Require PIN when opening the app'
                          : 'Protect the app with a 4-digit PIN',
                      value: settings.lockEnabled,
                      onChanged: (value) => _onLockToggle(value, settings),
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsSwitchTile(
                      icon: Icons.fingerprint,
                      title: 'Biometric unlock',
                      iconColor: const Color(0xFF6366F1),
                      subtitle: _biometricSubtitle(settings),
                      value: settings.useBiometric,
                      onChanged:
                          settings.lockEnabled && _biometricAvailable == true
                              ? (value) => _onBiometricToggle(value, settings)
                              : null,
                    ),
                    if (settings.lockEnabled) ...[
                      _SettingsDivider(isDark: isDark),
                      _SettingsTile(
                        icon: Icons.timer_outlined,
                        title: 'Auto-lock delay',
                        iconColor: const Color(0xFF6366F1),
                        subtitle:
                            _autoLockSubtitle(settings.autoLockTimeoutSeconds),
                        onTap: () => _pickAutoLockTimeout(settings),
                      ),
                      _SettingsDivider(isDark: isDark),
                      _SettingsTile(
                        icon: Icons.pin_outlined,
                        title: 'Change PIN',
                        iconColor: const Color(0xFF6366F1),
                        subtitle: 'Update your 4-digit unlock PIN',
                        onTap: () => _changePin(settings),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Backup & restore',
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.backup_outlined,
                      title: 'Export backup',
                      iconColor: MColors.incomeGreen,
                      subtitle: _isBackupBusy
                          ? 'Please wait...'
                          : 'Choose full ZIP backup or lightweight JSON data',
                      onTap: _isBackupBusy ? null : _showExportBackupOptions,
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.restore_outlined,
                      title: 'Restore backup',
                      iconColor: MColors.incomeGreen,
                      subtitle:
                          'Replace current data from a .zip or .json backup',
                      onTap: _isBackupBusy ? null : _restoreBackup,
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.table_chart_outlined,
                      title: 'Export all transactions (CSV)',
                      iconColor: MColors.incomeGreen,
                      subtitle: _isExportBusy
                          ? 'Please wait...'
                          : 'Full spreadsheet export for Excel or Google Sheets',
                      onTap: _isExportBusy || _isBackupBusy || _isReportBusy
                          ? null
                          : () => _exportCsv(settings),
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.picture_as_pdf_outlined,
                      title: 'Monthly report (CSV + PDF)',
                      iconColor: MColors.incomeGreen,
                      subtitle: _isReportBusy
                          ? 'Please wait...'
                          : 'Pick a month and share income, expense, and transactions',
                      onTap: _isExportBusy || _isBackupBusy || _isReportBusy
                          ? null
                          : () => _exportMonthlyReport(settings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'Clear & reset',
                child: Column(
                  children: [
                    if (kDebugMode) ...[
                      _SettingsTile(
                        icon: Icons.playlist_add_check_outlined,
                        title: 'Load sample data',
                        iconColor: const Color(0xFF6366F1),
                        subtitle:
                            'Load mock transactions, subscriptions, and budgets for testing',
                        onTap: _loadSampleData,
                      ),
                      _SettingsDivider(isDark: isDark),
                    ],
                    _SettingsTile(
                      icon: Icons.cleaning_services_outlined,
                      title: 'Clear data',
                      iconColor: MColors.expenseRed,
                      subtitle:
                          'Select specific data to remove (transactions, budgets, etc.)',
                      onTap: _showClearDataSheet,
                      destructive: true,
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.delete_forever_outlined,
                      title: 'Reset all data',
                      subtitle: 'Delete everything and restore app defaults',
                      onTap: _resetAllData,
                      destructive: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              _SettingsSectionCard(
                isDark: isDark,
                title: 'About',
                child: Column(
                  children: [
                    // Editorial App Branding Header Tile
                    Container(
                      padding: const EdgeInsets.all(MSizes.md),
                      decoration: BoxDecoration(
                        color: MColors.primary
                            .withValues(alpha: isDark ? 0.12 : 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: MColors.primary
                              .withValues(alpha: isDark ? 0.25 : 0.18),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: MColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      AppBranding.displayName,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? MColors.darkInkPrimary
                                            : MColors.lightInkPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: MColors.primary
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'v${AppBranding.version}',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: MColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Personal finance, offline & private.',
                                  style: TextStyle(
                                    fontSize: 11.5,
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
                    ),
                    const SizedBox(height: 10),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.offline_bolt_outlined,
                      title: 'Offline & private',
                      iconColor: isDark
                          ? MColors.darkInkTertiary
                          : MColors.lightInkSecondary,
                      subtitle:
                          'All data stays strictly on your device. Zero trackers, no cloud sync.',
                    ),
                    _SettingsDivider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.feedback_outlined,
                      title: 'Send feedback',
                      iconColor: isDark
                          ? MColors.darkInkTertiary
                          : MColors.lightInkSecondary,
                      subtitle:
                          'Report bugs or share feature ideas directly with developer',
                      onTap: _sendFeedback,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.6,
      color: isDark ? MColors.darkDivider : MColors.lightDivider,
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.isDark,
    required this.title,
    required this.child,
  });

  final bool isDark;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final cardBg = isDark ? MColors.cardDark : MColors.cardLight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color:
                    isDark ? MColors.darkInkTertiary : MColors.lightInkTertiary,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.iconColor,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final accent =
        destructive ? MColors.expenseRed : (iconColor ?? MColors.primary);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4.0,
            vertical: 10.0,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: destructive
                            ? MColors.expenseRed
                            : (isDark
                                ? MColors.darkInkPrimary
                                : MColors.lightInkPrimary),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? MColors.darkInkSecondary
                              : MColors.lightInkSecondary,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: isDark
                      ? MColors.darkInkTertiary
                      : MColors.lightInkTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final accent = iconColor ?? MColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onChanged!(!value);
              },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4.0,
            vertical: 8.0,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? MColors.darkInkPrimary
                            : MColors.lightInkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? MColors.darkInkSecondary
                            : MColors.lightInkSecondary,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged == null
                    ? null
                    : (newVal) {
                        HapticFeedback.lightImpact();
                        onChanged!(newVal);
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
