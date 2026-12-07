import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finora/core/security/lock_service.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> store = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return store[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      store.remove(key);
    } else {
      store[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    store.remove(key);
  }
}

void main() {
  test('LockService hashes PIN with per-PIN salt and verifies accurately',
      () async {
    final storage = _InMemorySecureStorage();
    final lock = LockService(secureStorage: storage);

    await lock.setPin('1234');
    final stored = storage.store['app_pin_hash']!;
    expect(stored.startsWith('v2:'), isTrue);
    expect(await lock.verifyPin('1234'), isTrue);
    expect(await lock.verifyPin('0000'), isFalse);
  });

  test('LockService upgrades legacy unsalted SHA-256 PIN on verify', () async {
    final storage = _InMemorySecureStorage();
    storage.store['app_pin_hash'] =
        sha256.convert(utf8.encode('5678')).toString();
    final lock = LockService(secureStorage: storage);

    expect(await lock.verifyPin('5678'), isTrue);
    expect(storage.store['app_pin_hash']!.startsWith('v2:'), isTrue);
  });

  test('LockService enforces cooldown after 5 failed PIN attempts', () async {
    var now = DateTime(2026, 1, 1, 12, 0, 0);
    final storage = _InMemorySecureStorage();
    final lock = LockService(secureStorage: storage, clock: () => now);

    await lock.setPin('4321');
    for (var i = 0; i < 4; i++) {
      expect(await lock.verifyPin('0000'), isFalse);
    }

    await expectLater(
      lock.verifyPin('0000'),
      throwsA(isA<LockException>()),
    );
    await expectLater(
      lock.verifyPin('4321'),
      throwsA(isA<LockException>()),
    );

    now = now.add(const Duration(seconds: 31));
    expect(await lock.verifyPin('4321'), isTrue);
  });
}
