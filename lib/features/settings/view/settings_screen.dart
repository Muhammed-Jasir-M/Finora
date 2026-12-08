import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/notifications/notification_service.dart';
import 'package:finora/core/update/app_update_service.dart';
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
import 'package:finora/data/seed/default_accounts.dart';
import 'package:finora/data/seed/default_categories.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/security/view/pin_entry_sheet.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/features/settings/widgets/app_update_dialog.dart';
import 'package:finora/features/settings/widgets/settings_profile_section.dart';
import 'package:finora/features/settings/widgets/settings_sheets.dart';
import 'package:finora/features/settings/widgets/settings_tiles.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/data/seed/sample_data_seeder.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';
import 'package:finora/shared/widgets/currency_picker_sheet.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/month_picker_sheet.dart';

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
  bool _isCheckingUpdate = false;
  AppUpdateInfo? _lastUpdateInfo;
  bool? _biometricAvailable;
  ReminderSettings _reminderSettings = ReminderSettingsStorage.read();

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
    final accountRepo = context.read<AccountBloc>().repository;
    final goalRepo = context.read<GoalBloc>().repository;
    final debtRepo = context.read<DebtBloc>().repository;

    final transactionCount = (await transactionRepo.getAll()).length;
    final budgetCount = (await budgetRepo.getAll()).length;
    final categoryCount = (await categoryRepo.getAll()).length;
    final recurringCount = (await recurringRepo.getRecurring()).length;
    final accountCount = accountRepo.getAll().length;
    final goalCount = goalRepo.getAll().length;
    final debtCount = debtRepo.getAll().length;

    if (!mounted) return;

    final selection = await showClearDataOptionsSheet(
      context,
      transactionCount: transactionCount,
      budgetCount: budgetCount,
      categoryCount: categoryCount,
      recurringCount: recurringCount,
      accountCount: accountCount,
      goalCount: goalCount,
      debtCount: debtCount,
    );
    if (selection == null || !mounted) return;

    final clearTransactions = selection.clearTransactions;
    final clearBudgets = selection.clearBudgets;
    final clearCategories = selection.clearCategories;
    final clearRecurring = selection.clearRecurring;
    final clearAccounts = selection.clearAccounts;
    final clearGoals = selection.clearGoals;
    final clearDebts = selection.clearDebts;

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
    final accountBloc = context.read<AccountBloc>();
    final goalBloc = context.read<GoalBloc>();
    final debtBloc = context.read<DebtBloc>();

    final clearedNames = <String>[];

    if (clearTransactions) {
      await ReceiptStorage().clearAll();
      await transactionBloc.repository.clearAll();
      transactionBloc.add(LoadTransaction());
      clearedNames.add('Transactions');
    }

    if (clearAccounts) {
      await accountBloc.repository.clearAll();
      await DefaultAccountsSeeder.seedIfEmpty(
        accountRepository: accountBloc.repository,
      );
      accountBloc.add(LoadAccounts());
      clearedNames.add('Accounts');
    }

    if (clearGoals) {
      await goalBloc.repository.clearAll();
      goalBloc.add(LoadGoals());
      clearedNames.add('Goals');
    }

    if (clearDebts) {
      await debtBloc.repository.clearAll();
      debtBloc.add(LoadDebts());
      clearedNames.add('Debts');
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
      recurringRepository: context.read<RecurringBloc>().repository,
      accountRepository: context.read<AccountBloc>().repository,
      goalRepository: context.read<GoalBloc>().repository,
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

  Future<void> _updateReminders(ReminderSettings next) async {
    setState(() => _reminderSettings = next);
    await ReminderSettingsStorage.save(next);
    if (next.billDebtRemindersEnabled ||
        next.backupReminderFrequency != BackupReminderFrequency.off) {
      await NotificationService.instance.requestPermissionIfNeeded();
    }
    if (!mounted) return;
    final recurring = context.read<RecurringBloc>().repository.getAll();
    final debts = context.read<DebtBloc>().repository.getAll();
    await NotificationService.instance.rescheduleAll(
      recurring: recurring,
      debts: debts,
      settings: next,
    );
  }

  Future<void> _saveBackupToFolder() async {
    setState(() => _isBackupBusy = true);
    try {
      final bytes = await _backupService().buildZipBytes();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'Save Finora Backup',
        fileName: 'finora_backup_$timestamp.zip',
        bytes: Uint8List.fromList(bytes),
      );
      if (savedPath == null || !mounted) return;
      await ReminderSettingsStorage.markBackupExported();
      if (!mounted) return;
      setState(() => _reminderSettings = ReminderSettingsStorage.read());
      MHelperFunctions.showSuccessSnackBar(
        context,
        title: 'Backup saved',
        message: 'Backup saved to your chosen phone folder.',
      );
    } on BackupException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Save failed',
        message: e.message,
      );
    } finally {
      if (mounted) setState(() => _isBackupBusy = false);
    }
  }

  Future<void> _checkForUpdates() async {
    if (_isCheckingUpdate) return;
    setState(() => _isCheckingUpdate = true);
    final service = AppUpdateService();
    try {
      final info = await service.checkForUpdate();
      if (!mounted) return;
      setState(() => _lastUpdateInfo = info);

      if (info.hasUpdate) {
        await AppUpdateDialog.show(
          context,
          info: info,
          onDownload: () => service.openDownload(info),
        );
      } else {
        MHelperFunctions.showSuccessSnackBar(
          context,
          title: 'Up to Date',
          message: 'Finora v${info.currentVersion} is the latest version.',
        );
      }
    } on AppUpdateException catch (e) {
      if (!mounted) return;
      MHelperFunctions.showErrorSnackBar(
        context,
        title: 'Update Check Failed',
        message: e.message,
      );
    } finally {
      if (mounted) setState(() => _isCheckingUpdate = false);
    }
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

  Future<MonthlyReportFormat?> _pickReportFormat(DateTime month) {
    final title = DateFormat('MMMM yyyy').format(month);
    return showMonthlyReportFormatSheet(context, monthTitle: title);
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
        message: 'PIN protection has been turned off',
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
          message: 'You can now unlock Finora with biometrics',
        );
        return;
      }

      settingsBloc.add(UpdateUseBiometric(false));
      if (!mounted) return;
      MHelperFunctions.showSuccessSnackBar(
        context,
        title: 'Biometric unlock disabled',
        message: 'PIN will still be required to unlock the app',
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
    final canUseBiometrics =
        settings.useBiometric && _biometricAvailable == true;

    final verified = await PinEntrySheet.show(
      context: context,
      mode: PinEntryMode.verifyCurrent,
      verifyPin: repository.verifyPin,
      showBiometric: canUseBiometrics,
      onBiometricVerify: canUseBiometrics
          ? () => repository.lockService.authenticateWithBiometrics(
                reason: 'Verify identity to change your PIN',
              )
          : null,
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
      message: 'Your new 4-digit PIN is active',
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
    final selected = await showAutoLockTimeoutSheet(
      context,
      currentSeconds: settings.autoLockTimeoutSeconds,
    );
    if (selected != null && mounted) {
      context.read<SettingsBloc>().add(UpdateAutoLockTimeout(selected));
    }
  }

  Future<void> _exportBackup() async {
    setState(() => _isBackupBusy = true);
    try {
      await _backupService().exportAndShare();
      await ReminderSettingsStorage.markBackupExported();
      if (!mounted) return;
      setState(() => _reminderSettings = ReminderSettingsStorage.read());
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
      await ReminderSettingsStorage.markBackupExported();
      if (!mounted) return;
      setState(() => _reminderSettings = ReminderSettingsStorage.read());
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
    final format = await showExportBackupOptionsSheet(context);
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

    final pickedFile = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['zip', 'json'],
    );
    if (!mounted) return;
    if (pickedFile == null || pickedFile.path == null) return;

    final backupService = _backupService();
    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    final debtBloc = context.read<DebtBloc>();
    final recurringBloc = context.read<RecurringBloc>();
    final accountBloc = context.read<AccountBloc>();
    final goalBloc = context.read<GoalBloc>();

    setState(() => _isBackupBusy = true);
    try {
      await backupService.restoreFromFile(pickedFile.path!);

      transactionBloc.add(LoadTransaction());
      categoryBloc.add(LoadCategories());
      budgetBloc.add(LoadBudgets());
      settingsBloc.add(LoadSettings());
      debtBloc.add(LoadDebts());
      recurringBloc.add(LoadRecurring());
      accountBloc.add(LoadAccounts());
      goalBloc.add(LoadGoals());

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
          'This will delete all transactions, categories, budgets, subscriptions, debts, photos, clear your PIN/app lock, and reset your profile, theme, and currency. This cannot be undone.',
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
    final accountBloc = context.read<AccountBloc>();
    final goalBloc = context.read<GoalBloc>();
    await ReceiptStorage().clearAll();
    await transactionBloc.repository.clearAll();
    await categoryBloc.repository.clearAll();
    await budgetBloc.repository.clearAll();
    await recurringBloc.repository.clearAll();
    await debtBloc.repository.clearAll();
    await accountBloc.repository.clearAll();
    await goalBloc.repository.clearAll();
    await settingsBloc.repository.resetToDefaults();
    await DefaultCategoriesSeeder.seedIfEmpty(
      categoryRepository: categoryBloc.repository,
    );
    await DefaultAccountsSeeder.seedIfEmpty(
      accountRepository: accountBloc.repository,
    );
    transactionBloc.add(LoadTransaction());
    categoryBloc.add(LoadCategories());
    budgetBloc.add(LoadBudgets());
    recurringBloc.add(LoadRecurring());
    debtBloc.add(LoadDebts());
    accountBloc.add(LoadAccounts());
    goalBloc.add(LoadGoals());
    settingsBloc.add(LoadSettings());

    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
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
          'This will clear all current transactions, categories, budgets, subscriptions, and debts, and load sample data for testing.',
      confirmLabel: 'Load Data',
      isDestructive: true,
      icon: Icons.playlist_add_check_outlined,
    );
    if (!confirmed || !mounted) return;

    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final recurringBloc = context.read<RecurringBloc>();
    final debtBloc = context.read<DebtBloc>();
    final accountBloc = context.read<AccountBloc>();
    final goalBloc = context.read<GoalBloc>();

    try {
      await SampleDataSeeder.seedSampleData(
        categoryRepository: categoryBloc.repository,
        budgetRepository: budgetBloc.repository,
        transactionRepository: transactionBloc.repository,
        recurringRepository: recurringBloc.repository,
        debtRepository: debtBloc.repository,
        accountRepository: accountBloc.repository,
        goalRepository: goalBloc.repository,
      );

      transactionBloc.add(LoadTransaction());
      categoryBloc.add(LoadCategories());
      budgetBloc.add(LoadBudgets());
      recurringBloc.add(LoadRecurring());
      debtBloc.add(LoadDebts());
      accountBloc.add(LoadAccounts());
      goalBloc.add(LoadGoals());

      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Loaded',
        message: 'Sample data loaded successfully',
        bgColor: Colors.green,
        icon: Icons.check_circle,
      );
    } catch (_) {
      if (!mounted) return;
      MHelperFunctions.showSnackBar(
        context: context,
        title: 'Error',
        message: 'Failed to load sample data. Please try again.',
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
      appBar: tabScreenAppBar(
        context,
        title: 'Settings',
        showBackArrow: true,
      ),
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
              SettingsSectionCard(
                isDark: isDark,
                title: 'Profile',
                child: SettingsProfileSection(
                  userName: settings.userName,
                  isEditing: _isEditingName,
                  nameController: _nameController,
                  onNameChanged: (_) => setState(() {}),
                  onStartEdit: () => setState(() => _isEditingName = true),
                  onCancelEdit: () => _cancelNameEdit(settings.userName),
                  onSave: _saveName,
                ),
              ),
              const SizedBox(height: MSizes.md),
              SettingsSectionCard(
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
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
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
              SettingsSectionCard(
                isDark: isDark,
                title: 'Security',
                child: Column(
                  children: [
                    SettingsSwitchTile(
                      icon: Icons.lock_outline,
                      title: 'App lock',
                      iconColor: const Color(0xFF6366F1),
                      subtitle: settings.lockEnabled
                          ? 'Require PIN when opening the app'
                          : 'Protect the app with a 4-digit PIN',
                      value: settings.lockEnabled,
                      onChanged: (value) => _onLockToggle(value, settings),
                    ),
                    if (settings.lockEnabled) ...[
                      SettingsDivider(isDark: isDark),
                      SettingsSwitchTile(
                        icon: Icons.fingerprint,
                        title: 'Biometric unlock',
                        iconColor: const Color(0xFF6366F1),
                        subtitle: _biometricSubtitle(settings),
                        value: settings.useBiometric,
                        onChanged: _biometricAvailable == true
                            ? (value) => _onBiometricToggle(value, settings)
                            : null,
                      ),
                      SettingsDivider(isDark: isDark),
                      SettingsTile(
                        icon: Icons.timer_outlined,
                        title: 'Auto-lock delay',
                        iconColor: const Color(0xFF6366F1),
                        subtitle:
                            _autoLockSubtitle(settings.autoLockTimeoutSeconds),
                        onTap: () => _pickAutoLockTimeout(settings),
                      ),
                      SettingsDivider(isDark: isDark),
                      SettingsTile(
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
              SettingsSectionCard(
                isDark: isDark,
                title: 'Backup & restore',
                child: Column(
                  children: [
                    SettingsTile(
                      icon: Icons.backup_outlined,
                      title: 'Export backup',
                      iconColor: MColors.incomeGreen,
                      subtitle: _isBackupBusy
                          ? 'Please wait...'
                          : 'Choose full ZIP backup or lightweight JSON data',
                      onTap: _isBackupBusy ? null : _showExportBackupOptions,
                    ),
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
                      icon: Icons.save_alt_rounded,
                      title: 'Save backup to phone folder',
                      iconColor: MColors.incomeGreen,
                      subtitle:
                          'Save a .zip backup directly to Downloads or any folder',
                      onTap: _isBackupBusy ? null : _saveBackupToFolder,
                    ),
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
                      icon: Icons.restore_outlined,
                      title: 'Restore backup',
                      iconColor: MColors.incomeGreen,
                      subtitle:
                          'Replace current data from a .zip or .json backup',
                      onTap: _isBackupBusy ? null : _restoreBackup,
                    ),
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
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
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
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
              SettingsSectionCard(
                isDark: isDark,
                title: 'Clear & reset',
                child: Column(
                  children: [
                    if (kDebugMode) ...[
                      SettingsTile(
                        icon: Icons.playlist_add_check_outlined,
                        title: 'Load sample data',
                        iconColor: const Color(0xFF6366F1),
                        subtitle:
                            'Load mock transactions, subscriptions, and budgets for testing',
                        onTap: _loadSampleData,
                      ),
                      SettingsDivider(isDark: isDark),
                    ],
                    SettingsTile(
                      icon: Icons.cleaning_services_outlined,
                      title: 'Clear data',
                      iconColor: MColors.expenseRed,
                      subtitle:
                          'Select specific data to remove (transactions, budgets, etc.)',
                      onTap: _showClearDataSheet,
                      destructive: true,
                    ),
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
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
              SettingsSectionCard(
                isDark: isDark,
                title: 'Reminders',
                child: Column(
                  children: [
                    if (_reminderSettings.isBackupDue) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: MColors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.backup_outlined,
                              size: 18,
                              color: MColors.primary,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Backup reminder: export a .zip backup to protect your data.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _saveBackupToFolder,
                              icon: const Icon(Icons.save_alt_rounded, size: 16),
                              label: const Text('Save Now'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SettingsSwitchTile(
                      icon: Icons.notifications_active_outlined,
                      title: 'Bill & debt due reminders',
                      iconColor: MColors.primary,
                      subtitle:
                          'Offline 9:00 AM alerts before bills & debts are due',
                      value: _reminderSettings.billDebtRemindersEnabled,
                      onChanged: (val) => _updateReminders(
                        _reminderSettings.copyWith(
                          billDebtRemindersEnabled: val,
                        ),
                      ),
                    ),
                    if (_reminderSettings.billDebtRemindersEnabled) ...[
                      SettingsDivider(isDark: isDark),
                      SettingsTile(
                        icon: Icons.schedule_outlined,
                        title: 'Remind me before due date',
                        iconColor: MColors.primary,
                        subtitle:
                            '${_reminderSettings.reminderDaysBefore} ${_reminderSettings.reminderDaysBefore == 1 ? 'day' : 'days'} before',
                        onTap: () async {
                          final selected = await showReminderDaysBeforeSheet(
                            context,
                            currentDays: _reminderSettings.reminderDaysBefore,
                          );
                          if (selected != null &&
                              selected != _reminderSettings.reminderDaysBefore) {
                            await _updateReminders(
                              _reminderSettings.copyWith(
                                reminderDaysBefore: selected,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
                      icon: Icons.event_repeat_outlined,
                      title: 'Backup reminder schedule',
                      iconColor: MColors.incomeGreen,
                      subtitle: _reminderSettings.backupReminderFrequency.label,
                      onTap: () async {
                        final selected =
                            await showBackupReminderFrequencySheet(
                          context,
                          currentFrequency:
                              _reminderSettings.backupReminderFrequency,
                        );
                        if (selected != null &&
                            selected !=
                                _reminderSettings.backupReminderFrequency) {
                          await _updateReminders(
                            _reminderSettings.copyWith(
                              backupReminderFrequency: selected,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              SettingsSectionCard(
                isDark: isDark,
                title: 'App Updates',
                child: Column(
                  children: [
                    SettingsTile(
                      icon: Icons.sync_rounded,
                      title: 'Check for Updates',
                      iconColor: MColors.primary,
                      subtitle: _isCheckingUpdate
                          ? 'Checking GitHub for new releases...'
                          : (_lastUpdateInfo?.hasUpdate == true
                              ? 'Update available: v${_lastUpdateInfo!.latestVersion}'
                              : 'App is up to date (v${AppBranding.version})'),
                      trailing: _isCheckingUpdate
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: (_lastUpdateInfo?.hasUpdate == true
                                        ? MColors.primary
                                        : MColors.incomeGreen)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _lastUpdateInfo?.hasUpdate == true
                                    ? 'UPDATE'
                                    : 'LATEST',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: _lastUpdateInfo?.hasUpdate == true
                                      ? MColors.primary
                                      : MColors.incomeGreen,
                                ),
                              ),
                            ),
                      onTap: _checkForUpdates,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MSizes.md),
              SettingsSectionCard(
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
                                    if (kDebugMode) ...[
                                      const SizedBox(width: MSizes.xs),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: MColors.terracotta
                                              .withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(
                                            MSizes.borderRadiusSm,
                                          ),
                                        ),
                                        child: const Text(
                                          'DEBUG',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                            color: MColors.terracotta,
                                          ),
                                        ),
                                      ),
                                    ],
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
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
                      icon: Icons.offline_bolt_outlined,
                      title: 'Offline & private',
                      iconColor: isDark
                          ? MColors.darkInkTertiary
                          : MColors.lightInkSecondary,
                      subtitle:
                          'All data stays strictly on your device. Zero trackers, no cloud sync.',
                    ),
                    SettingsDivider(isDark: isDark),
                    SettingsTile(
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

