import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class HiveBoxOpenException implements Exception {
  HiveBoxOpenException(this.boxName, {this.quarantinePath});

  final String boxName;
  final String? quarantinePath;

  @override
  String toString() => 'Unable to open local storage box "$boxName".';
}

Future<Box<T>> openBoxSafely<T>(String name) async {
  try {
    if (Hive.isBoxOpen(name)) {
      return Hive.box<T>(name);
    }
    return await Hive.openBox<T>(name);
  } on HiveError catch (error) {
    debugPrint('Hive box "$name" failed to open: $error');
    if (Hive.isBoxOpen(name)) {
      await Hive.box(name).close();
    }
    final quarantinePath = await _quarantineBoxFiles(name);
    throw HiveBoxOpenException(name, quarantinePath: quarantinePath);
  }
}

Future<Box> openUntypedBoxSafely(String name) async {
  try {
    if (Hive.isBoxOpen(name)) {
      return Hive.box(name);
    }
    return await Hive.openBox(name);
  } on HiveError catch (error) {
    debugPrint('Hive box "$name" failed to open: $error');
    if (Hive.isBoxOpen(name)) {
      await Hive.box(name).close();
    }
    final quarantinePath = await _quarantineBoxFiles(name);
    throw HiveBoxOpenException(name, quarantinePath: quarantinePath);
  }
}

/// Copies the original box files to a timestamped quarantine directory without
/// deleting or modifying the originals.
Future<String?> _quarantineBoxFiles(String name) async {
  try {
    final docsDir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final quarantineDir = Directory(
      p.join(docsDir.path, 'quarantine', '${timestamp}_$name'),
    );

    var copiedAny = false;
    for (final ext in const ['.hive', '.lock']) {
      final source = File(p.join(docsDir.path, '$name$ext'));
      if (await source.exists()) {
        if (!await quarantineDir.exists()) {
          await quarantineDir.create(recursive: true);
        }
        await source.copy(p.join(quarantineDir.path, '$name$ext'));
        copiedAny = true;
      }
    }
    return copiedAny ? quarantineDir.path : null;
  } catch (e) {
    debugPrint('Failed to quarantine box "$name": $e');
    return null;
  }
}

/// Explicitly deletes a corrupted box ONLY after user confirmation.
Future<void> deleteBoxAfterUserConfirmation(String name) async {
  if (Hive.isBoxOpen(name)) {
    await Hive.box(name).close();
  }
  await Hive.deleteBoxFromDisk(name);
}
