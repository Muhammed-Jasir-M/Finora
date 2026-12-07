import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum BackupReminderFrequency {
  off,
  weekly,
  monthly;

  String get label => switch (this) {
        BackupReminderFrequency.off => 'Off',
        BackupReminderFrequency.weekly => 'Weekly',
        BackupReminderFrequency.monthly => 'Monthly',
      };
}

class ReminderSettings {
  const ReminderSettings({
    this.billDebtRemindersEnabled = true,
    this.reminderDaysBefore = 1,
    this.backupReminderFrequency = BackupReminderFrequency.weekly,
    this.lastBackupExportAt,
    this.backupFolderPath,
  });

  final bool billDebtRemindersEnabled;
  final int reminderDaysBefore;
  final BackupReminderFrequency backupReminderFrequency;
  final DateTime? lastBackupExportAt;
  final String? backupFolderPath;

  bool get isBackupDue {
    if (backupReminderFrequency == BackupReminderFrequency.off) return false;
    final last = lastBackupExportAt;
    if (last == null) return true;
    final daysSince = DateTime.now().difference(last).inDays;
    return backupReminderFrequency == BackupReminderFrequency.weekly
        ? daysSince >= 7
        : daysSince >= 30;
  }

  ReminderSettings copyWith({
    bool? billDebtRemindersEnabled,
    int? reminderDaysBefore,
    BackupReminderFrequency? backupReminderFrequency,
    DateTime? lastBackupExportAt,
    String? backupFolderPath,
  }) {
    return ReminderSettings(
      billDebtRemindersEnabled:
          billDebtRemindersEnabled ?? this.billDebtRemindersEnabled,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      backupReminderFrequency:
          backupReminderFrequency ?? this.backupReminderFrequency,
      lastBackupExportAt: lastBackupExportAt ?? this.lastBackupExportAt,
      backupFolderPath: backupFolderPath ?? this.backupFolderPath,
    );
  }
}

class ReminderSettingsStorage {
  ReminderSettingsStorage._();

  static const _boxName = 'app_settings';
  static const _billDebtEnabledKey = 'reminder_bill_debt_enabled';
  static const _daysBeforeKey = 'reminder_days_before';
  static const _backupFreqKey = 'reminder_backup_frequency';
  static const _lastBackupKey = 'reminder_last_backup_at';
  static const _backupFolderKey = 'reminder_backup_folder_path';

  static ReminderSettings read() {
    if (!Hive.isBoxOpen(_boxName)) return const ReminderSettings();
    final box = Hive.box(_boxName);
    final enabled = box.get(_billDebtEnabledKey) as bool? ?? true;
    final daysBefore = box.get(_daysBeforeKey) as int? ?? 1;
    final freqName = box.get(_backupFreqKey) as String? ?? 'weekly';
    final freq = BackupReminderFrequency.values.firstWhere(
      (f) => f.name == freqName,
      orElse: () => BackupReminderFrequency.weekly,
    );
    final lastIso = box.get(_lastBackupKey) as String?;
    final folderPath = box.get(_backupFolderKey) as String?;
    return ReminderSettings(
      billDebtRemindersEnabled: enabled,
      reminderDaysBefore: daysBefore == 2 ? 2 : 1,
      backupReminderFrequency: freq,
      lastBackupExportAt: lastIso != null ? DateTime.tryParse(lastIso) : null,
      backupFolderPath: folderPath,
    );
  }

  static Future<void> save(ReminderSettings settings) async {
    if (!Hive.isBoxOpen(_boxName)) return;
    final box = Hive.box(_boxName);
    await box.put(_billDebtEnabledKey, settings.billDebtRemindersEnabled);
    await box.put(_daysBeforeKey, settings.reminderDaysBefore);
    await box.put(_backupFreqKey, settings.backupReminderFrequency.name);
    if (settings.backupFolderPath != null) {
      await box.put(_backupFolderKey, settings.backupFolderPath);
    }
    if (settings.lastBackupExportAt != null) {
      await box.put(
        _lastBackupKey,
        settings.lastBackupExportAt!.toUtc().toIso8601String(),
      );
    }
  }

  static Future<void> markBackupExported() async {
    final current = read();
    await save(current.copyWith(lastBackupExportAt: DateTime.now()));
  }
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _channelId = 'finora_reminders';
  static const _channelName = 'Finora Reminders';
  static const _channelDesc =
      'Offline reminders for upcoming bills, debts, and backups';
  static const _backupNotificationId = 3000;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Computes 9:00 AM [daysBefore] prior to [dueDate], or `null` if already past.
  static DateTime? computeReminderDate(
    DateTime dueDate, {
    required int daysBefore,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final targetDay = dueDate.subtract(Duration(days: daysBefore));
    final scheduled = DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      9,
      0,
    );
    if (!scheduled.isAfter(reference)) return null;
    return scheduled;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  Future<bool> requestPermissionIfNeeded() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final granted = await android.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<void> rescheduleAll({
    required List<RecurringTransactionModel> recurring,
    required List<DebtModel> debts,
    required ReminderSettings settings,
  }) async {
    await initialize();
    await _plugin.cancelAll();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );

    if (settings.billDebtRemindersEnabled) {
      var id = 1000;
      for (final item in recurring) {
        if (!item.isActive) continue;
        final scheduled = computeReminderDate(
          item.nextDueDate,
          daysBefore: settings.reminderDaysBefore,
        );
        if (scheduled == null) continue;
        await _plugin.zonedSchedule(
          id++,
          'Upcoming Bill Reminder',
          '${item.title} is due in ${settings.reminderDaysBefore} ${settings.reminderDaysBefore == 1 ? 'day' : 'days'}.',
          tz.TZDateTime.from(scheduled, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        if (id >= 1999) break;
      }

      var debtNotifId = 2000;
      for (final debt in debts) {
        if (debt.isSettled || debt.remainingAmount <= 0 || debt.dueDate == null) {
          continue;
        }
        final scheduled = computeReminderDate(
          debt.dueDate!,
          daysBefore: settings.reminderDaysBefore,
        );
        if (scheduled == null) continue;
        await _plugin.zonedSchedule(
          debtNotifId++,
          'Debt Due Soon',
          'Payment reminder for ${debt.capitalizedPersonName} in ${settings.reminderDaysBefore} ${settings.reminderDaysBefore == 1 ? 'day' : 'days'}.',
          tz.TZDateTime.from(scheduled, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        if (debtNotifId >= 2999) break;
      }
    }

    if (settings.backupReminderFrequency != BackupReminderFrequency.off) {
      final now = DateTime.now();
      final nextBackup = DateTime(now.year, now.month, now.day, 10, 0)
          .add(const Duration(days: 7));
      final match = settings.backupReminderFrequency ==
              BackupReminderFrequency.weekly
          ? DateTimeComponents.dayOfWeekAndTime
          : DateTimeComponents.dayOfMonthAndTime;
      await _plugin.zonedSchedule(
        _backupNotificationId,
        'Time to Back Up Finora',
        'Export a .zip backup in Settings to keep your financial history safe.',
        tz.TZDateTime.from(nextBackup, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: match,
      );
    }
  }
}
