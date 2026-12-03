import 'dart:convert';
import 'dart:io';

import 'package:finora/core/constants/app_branding.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.releaseUrl,
    this.downloadUrl,
    this.releaseNotes = '',
  });

  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String releaseUrl;
  final String? downloadUrl;
  final String releaseNotes;
}

class AppUpdateException implements Exception {
  AppUpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AppUpdateService {
  AppUpdateService({
    this.owner = AppBranding.githubOwner,
    this.repo = AppBranding.githubRepo,
    this.currentVersion = AppBranding.version,
  });

  final String owner;
  final String repo;
  final String currentVersion;

  static String normalizeVersion(String raw) {
    var v = raw.trim();
    if (v.startsWith('v') || v.startsWith('V')) {
      v = v.substring(1);
    }
    final plusIdx = v.indexOf('+');
    if (plusIdx != -1) {
      v = v.substring(0, plusIdx);
    }
    final dashIdx = v.indexOf('-');
    if (dashIdx != -1) {
      v = v.substring(0, dashIdx);
    }
    return v.trim();
  }

  /// Returns > 0 if [remote] > [current], 0 if equal, < 0 if [remote] < [current].
  static int compareVersions(String remote, String current) {
    final rParts = normalizeVersion(remote)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final cParts = normalizeVersion(current)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();

    final maxLen = rParts.length > cParts.length ? rParts.length : cParts.length;
    for (var i = 0; i < maxLen; i++) {
      final r = i < rParts.length ? rParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (r != c) return r.compareTo(c);
    }
    return 0;
  }

  static AppUpdateInfo parseReleasePayload(
    Map<String, dynamic> json, {
    required String currentVersion,
  }) {
    final tagName = (json['tag_name'] as String? ?? '').trim();
    final latest = normalizeVersion(tagName);
    final releaseUrl = (json['html_url'] as String? ?? '').trim();
    final notes = (json['body'] as String? ?? '').trim();

    String? apkUrl;
    final assets = json['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is Map) {
          final name = (asset['name'] as String? ?? '').toLowerCase();
          final url = asset['browser_download_url'] as String?;
          if (name.endsWith('.apk') && url != null && url.isNotEmpty) {
            apkUrl = url;
            break;
          }
        }
      }
    }

    return AppUpdateInfo(
      currentVersion: normalizeVersion(currentVersion),
      latestVersion: latest,
      hasUpdate: latest.isNotEmpty && compareVersions(latest, currentVersion) > 0,
      releaseUrl: releaseUrl,
      downloadUrl: apkUrl,
      releaseNotes: notes,
    );
  }

  static AppUpdateInfo parseTagPayload(
    Map<String, dynamic> tagJson, {
    required String owner,
    required String repo,
    required String currentVersion,
  }) {
    final tagName = (tagJson['name'] as String? ?? '').trim();
    final latest = normalizeVersion(tagName);
    final releaseUrl = 'https://github.com/$owner/$repo/releases/tag/$tagName';

    return AppUpdateInfo(
      currentVersion: normalizeVersion(currentVersion),
      latestVersion: latest,
      hasUpdate: latest.isNotEmpty && compareVersions(latest, currentVersion) > 0,
      releaseUrl: releaseUrl,
    );
  }

  Future<AppUpdateInfo> checkForUpdate() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final releaseUri = Uri.parse(
        'https://api.github.com/repos/$owner/$repo/releases/latest',
      );
      final response = await _getJson(client, releaseUri);
      if (response.statusCode == 200 && response.body is Map<String, dynamic>) {
        return parseReleasePayload(
          response.body as Map<String, dynamic>,
          currentVersion: currentVersion,
        );
      }

      // Fallback to tags if no GitHub Release is published yet.
      if (response.statusCode == 404) {
        final tagsUri = Uri.parse(
          'https://api.github.com/repos/$owner/$repo/tags?per_page=1',
        );
        final tagsRes = await _getJson(client, tagsUri);
        if (tagsRes.statusCode == 200 &&
            tagsRes.body is List &&
            (tagsRes.body as List).isNotEmpty) {
          final first = Map<String, dynamic>.from(
            (tagsRes.body as List).first as Map,
          );
          return parseTagPayload(
            first,
            owner: owner,
            repo: repo,
            currentVersion: currentVersion,
          );
        }
        return AppUpdateInfo(
          currentVersion: normalizeVersion(currentVersion),
          latestVersion: normalizeVersion(currentVersion),
          hasUpdate: false,
          releaseUrl: 'https://github.com/$owner/$repo/releases',
        );
      }

      throw AppUpdateException(
        'Unable to check for updates (HTTP ${response.statusCode}).',
      );
    } on AppUpdateException {
      rethrow;
    } catch (_) {
      throw AppUpdateException(
        'Could not reach GitHub. Check your internet connection.',
      );
    } finally {
      client.close();
    }
  }

  Future<({int statusCode, dynamic body})> _getJson(
    HttpClient client,
    Uri uri,
  ) async {
    final req = await client.getUrl(uri).timeout(const Duration(seconds: 8));
    req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    req.headers.set(HttpHeaders.userAgentHeader, 'Finora-App/$currentVersion');
    final res = await req.close().timeout(const Duration(seconds: 8));
    final raw = await res.transform(utf8.decoder).join();
    dynamic decoded;
    if (raw.isNotEmpty) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {}
    }
    return (statusCode: res.statusCode, body: decoded);
  }

  Future<bool> openDownload(AppUpdateInfo info) async {
    final target = (info.downloadUrl?.isNotEmpty == true)
        ? info.downloadUrl!
        : info.releaseUrl;
    final uri = Uri.tryParse(target);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
