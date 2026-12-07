import 'dart:convert';
import 'dart:math';

import 'package:finora/core/constants/app_branding.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class LockException implements Exception {
  LockException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LockService {
  LockService({
    FlutterSecureStorage? secureStorage,
    LocalAuthentication? localAuth,
    DateTime Function()? clock,
  })  : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
            ),
        _localAuth = localAuth ?? LocalAuthentication(),
        _clock = clock ?? DateTime.now;

  static const pinLength = 4;
  static const _pinHashKey = 'app_pin_hash';
  static const _hashPrefix = 'v2';
  static const _hashIterations = 10000;
  static const maxFailedAttempts = 5;
  static const lockoutDuration = Duration(seconds: 30);

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuth;
  final DateTime Function() _clock;

  int _failedAttempts = 0;
  DateTime? _lockedUntil;

  Future<bool> hasPin() async {
    final hash = await _readPinHash();
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    _validatePinFormat(pin);
    _failedAttempts = 0;
    _lockedUntil = null;
    await _writePinHash(_hashPinSalted(pin));
  }

  Future<bool> verifyPin(String pin) async {
    _validatePinFormat(pin);
    _ensureNotLockedOut();

    final stored = await _readPinHash();
    if (stored == null || stored.isEmpty) return false;

    bool matched = false;
    if (stored.startsWith('$_hashPrefix:')) {
      final parts = stored.split(':');
      if (parts.length == 3) {
        final salt = base64Decode(parts[1]);
        final expected = parts[2];
        matched = _deriveHash(pin, salt) == expected;
      }
    } else {
      // Backward compatibility for legacy unsalted SHA-256 hashes.
      matched = stored == _legacySha256(pin);
      if (matched) {
        await _writePinHash(_hashPinSalted(pin));
      }
    }

    if (matched) {
      _failedAttempts = 0;
      _lockedUntil = null;
      return true;
    }

    _failedAttempts++;
    if (_failedAttempts >= maxFailedAttempts) {
      _lockedUntil = _clock().add(lockoutDuration);
      _failedAttempts = 0;
      throw LockException(
        'Too many incorrect PIN attempts. Try again in ${lockoutDuration.inSeconds} seconds.',
      );
    }
    return false;
  }

  void _ensureNotLockedOut() {
    final lockedUntil = _lockedUntil;
    if (lockedUntil == null) return;
    final now = _clock();
    if (now.isBefore(lockedUntil)) {
      final remaining = lockedUntil.difference(now).inSeconds + 1;
      throw LockException(
        'Too many incorrect PIN attempts. Try again in $remaining seconds.',
      );
    }
    _lockedUntil = null;
  }

  Future<void> clearPin() async {
    _failedAttempts = 0;
    _lockedUntil = null;
    await _deletePinHash();
  }

  Future<bool> canUseBiometrics() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      if (!isSupported) return false;

      final canCheck = await _localAuth.canCheckBiometrics;
      if (canCheck) {
        final available = await _localAuth.getAvailableBiometrics();
        if (available.isNotEmpty) return true;
      }

      // Some Android OEMs (e.g. Honor) report an empty list even when enrolled.
      return isSupported && canCheck;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics({String? reason}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason ?? 'Unlock ${AppBranding.displayName}',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on MissingPluginException {
      throw LockException(
        'Biometrics plugin is not ready. Fully stop the app, then run flutter run again.',
      );
    } on PlatformException catch (e) {
      if (e.code == 'NotAvailable' ||
          e.code == 'NotEnrolled' ||
          e.code == 'PasscodeNotSet') {
        throw LockException(
          'Set up fingerprint or face unlock in your device settings first.',
        );
      }
      return false;
    }
  }

  Future<String?> _readPinHash() {
    return _guardStorage(
      () => _secureStorage.read(key: _pinHashKey),
    );
  }

  Future<void> _writePinHash(String hash) {
    return _guardStorage(
      () => _secureStorage.write(key: _pinHashKey, value: hash),
    );
  }

  Future<void> _deletePinHash() {
    return _guardStorage(
      () => _secureStorage.delete(key: _pinHashKey),
    );
  }

  Future<T> _guardStorage<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on MissingPluginException {
      throw LockException(
        'Secure storage is not ready. Fully stop the app, then run flutter run again.',
      );
    } on PlatformException catch (e) {
      throw LockException(
        e.message ?? 'Could not access secure storage on this device.',
      );
    }
  }

  void _validatePinFormat(String pin) {
    if (pin.length != pinLength || int.tryParse(pin) == null) {
      throw LockException('PIN must be $pinLength digits');
    }
  }

  String _hashPinSalted(String pin) {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final digest = _deriveHash(pin, salt);
    return '$_hashPrefix:${base64Encode(salt)}:$digest';
  }

  String _deriveHash(String pin, List<int> salt) {
    final pinBytes = utf8.encode(pin);
    var bytes = Uint8List.fromList([...salt, ...pinBytes]);
    for (var i = 0; i < _hashIterations; i++) {
      bytes = Uint8List.fromList(sha256.convert(bytes).bytes);
    }
    return sha256.convert(bytes).toString();
  }

  String _legacySha256(String pin) {
    return sha256.convert(utf8.encode(pin)).toString();
  }
}
