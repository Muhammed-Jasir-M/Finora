import 'package:flutter_test/flutter_test.dart';
import 'package:finora/core/notifications/notification_service.dart';

void main() {
  test('NotificationService.computeReminderDate returns 9 AM N days before', () {
    final now = DateTime(2026, 6, 10, 8, 0);
    final due = DateTime(2026, 6, 15, 18, 0);

    final oneDayBefore = NotificationService.computeReminderDate(
      due,
      daysBefore: 1,
      now: now,
    );
    expect(oneDayBefore, DateTime(2026, 6, 14, 9, 0));

    final twoDaysBefore = NotificationService.computeReminderDate(
      due,
      daysBefore: 2,
      now: now,
    );
    expect(twoDaysBefore, DateTime(2026, 6, 13, 9, 0));
  });

  test('NotificationService.computeReminderDate returns null if already past',
      () {
    final now = DateTime(2026, 6, 15, 10, 0);
    final due = DateTime(2026, 6, 15, 18, 0);

    expect(
      NotificationService.computeReminderDate(due, daysBefore: 1, now: now),
      isNull,
    );
  });

  test('ReminderSettings.isBackupDue respects frequency and last export date',
      () {
    expect(
      const ReminderSettings(
        backupReminderFrequency: BackupReminderFrequency.off,
      ).isBackupDue,
      isFalse,
    );

    expect(
      ReminderSettings(
        backupReminderFrequency: BackupReminderFrequency.weekly,
        lastBackupExportAt: DateTime.now().subtract(const Duration(days: 8)),
      ).isBackupDue,
      isTrue,
    );

    expect(
      ReminderSettings(
        backupReminderFrequency: BackupReminderFrequency.weekly,
        lastBackupExportAt: DateTime.now().subtract(const Duration(days: 2)),
      ).isBackupDue,
      isFalse,
    );
  });
}
