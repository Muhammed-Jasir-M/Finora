import 'package:flutter_test/flutter_test.dart';
import 'package:finora/core/update/app_update_service.dart';

void main() {
  test('AppUpdateService.compareVersions compares semantic versions accurately',
      () {
    expect(AppUpdateService.compareVersions('v1.5.1', '1.5.0'), greaterThan(0));
    expect(AppUpdateService.compareVersions('v1.6.0', '1.5.0+3'), greaterThan(0));
    expect(AppUpdateService.compareVersions('2.0.0', '1.9.9'), greaterThan(0));
    expect(AppUpdateService.compareVersions('v1.5.0', '1.5.0'), 0);
    expect(AppUpdateService.compareVersions('1.4.9', '1.5.0'), lessThan(0));
  });

  test('AppUpdateService.parseReleasePayload extracts APK asset and notes', () {
    final info = AppUpdateService.parseReleasePayload(
      {
        'tag_name': 'v1.6.0',
        'html_url': 'https://github.com/Muhammed-Jasir-M/Money-Tracker-App/releases/tag/v1.6.0',
        'body': 'Added multi-account wallets.',
        'assets': [
          {
            'name': 'finora-v1.6.0.apk',
            'browser_download_url': 'https://example.com/finora-v1.6.0.apk',
          },
        ],
      },
      currentVersion: '1.5.0',
    );

    expect(info.hasUpdate, isTrue);
    expect(info.latestVersion, '1.6.0');
    expect(info.downloadUrl, 'https://example.com/finora-v1.6.0.apk');
    expect(info.releaseNotes, 'Added multi-account wallets.');
  });

  test('AppUpdateService.parseTagPayload builds fallback release URL', () {
    final info = AppUpdateService.parseTagPayload(
      {'name': 'v1.5.0'},
      owner: 'Muhammed-Jasir-M',
      repo: 'Money-Tracker-App',
      currentVersion: '1.5.0',
    );

    expect(info.hasUpdate, isFalse);
    expect(
      info.releaseUrl,
      'https://github.com/Muhammed-Jasir-M/Money-Tracker-App/releases/tag/v1.5.0',
    );
  });
}
