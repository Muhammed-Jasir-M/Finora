import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/security/lock_service.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/security/view/pin_entry_sheet.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/shared/widgets/confirm_dialog.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.lockService,
    required this.onUnlocked,
    this.onBiometricAuthStateChanged,
    this.onResetAllData,
  });

  final LockService lockService;
  final VoidCallback onUnlocked;
  final ValueChanged<bool>? onBiometricAuthStateChanged;
  final Future<void> Function()? onResetAllData;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _biometricAvailable = false;
  bool _autoBiometricAttempted = false;
  bool _unlocked = false;
  String _entry = '';
  bool _isVerifying = false;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBiometricAvailability();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _tryBiometricUnlock(auto: true));
  }

  Future<void> _loadBiometricAvailability() async {
    final settingsState = context.read<SettingsBloc>().state;
    final useBiometric = settingsState is SettingsLoaded
        ? settingsState.settings.useBiometric
        : false;
    if (!useBiometric) return;

    final available = await widget.lockService.canUseBiometrics();
    if (!mounted) return;
    setState(() => _biometricAvailable = available);
  }

  Future<void> _tryBiometricUnlock({bool auto = false}) async {
    if (_unlocked || _isVerifying) return;
    if (auto) {
      if (_autoBiometricAttempted) return;
      _autoBiometricAttempted = true;
    }

    final settingsState = context.read<SettingsBloc>().state;
    if (settingsState is! SettingsLoaded ||
        !settingsState.settings.useBiometric) {
      return;
    }

    final available = await widget.lockService.canUseBiometrics();
    if (!available || !mounted || _unlocked) return;

    widget.onBiometricAuthStateChanged?.call(true);
    try {
      final authenticated =
          await widget.lockService.authenticateWithBiometrics();
      if (!mounted || _unlocked) return;

      if (authenticated) {
        _unlocked = true;
        widget.onUnlocked();
      }
    } finally {
      widget.onBiometricAuthStateChanged?.call(false);
    }
  }

  void _showPinError(String message) {
    HapticFeedback.mediumImpact();
    setState(() {
      _hasError = true;
      _errorMessage = message;
      _entry = '';
      _isVerifying = false;
    });
  }

  void _onDigit(String digit) {
    if (_unlocked || _isVerifying || _entry.length >= LockService.pinLength) {
      return;
    }
    setState(() {
      _hasError = false;
      _errorMessage = null;
      _entry += digit;
    });
    HapticFeedback.selectionClick();
    if (_entry.length == LockService.pinLength) {
      _verifyPin();
    }
  }

  void _onBackspace() {
    if (_unlocked || _isVerifying || _entry.isEmpty) return;
    setState(() {
      _hasError = false;
      _errorMessage = null;
      _entry = _entry.substring(0, _entry.length - 1);
    });
  }

  Future<void> _verifyPin() async {
    setState(() => _isVerifying = true);
    final valid = await widget.lockService.verifyPin(_entry);
    if (!mounted || _unlocked) return;

    if (valid) {
      _unlocked = true;
      widget.onUnlocked();
      return;
    }

    _showPinError('Incorrect PIN. Try again.');
  }

  Future<void> _onForgotPin(
    BuildContext navContext, {
    required bool canUseBiometrics,
  }) async {
    if (_unlocked || _isVerifying) return;

    await showModalBottomSheet<void>(
      context: navContext,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(MSizes.defaultSpace),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Forgot PIN?',
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: MSizes.xs),
                Text(
                  'Finora stores all data offline on your device with no cloud PIN recovery.',
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                        color: Theme.of(sheetContext)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                ),
                const SizedBox(height: MSizes.md),
                if (canUseBiometrics) ...[
                  ListTile(
                    leading: const Icon(
                      Icons.fingerprint,
                      color: MColors.primary,
                    ),
                    title: const Text(
                      'Reset PIN using biometrics',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Verify your fingerprint or face to set a new PIN',
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: MColors.outline.withValues(alpha: 0.35),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _resetPinViaBiometrics(navContext);
                    },
                  ),
                  const SizedBox(height: MSizes.sm),
                ],
                if (widget.onResetAllData != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_forever_outlined,
                      color: MColors.expenseRed,
                    ),
                    title: const Text(
                      'Reset all data & remove PIN',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: MColors.expenseRed,
                      ),
                    ),
                    subtitle: const Text(
                      'Erase all transactions, budgets, debts, and clear the PIN',
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: MColors.expenseRed.withValues(alpha: 0.35),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _confirmResetAllDataFromLock(navContext);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _resetPinViaBiometrics(BuildContext navContext) async {
    widget.onBiometricAuthStateChanged?.call(true);
    var authenticated = false;
    try {
      authenticated = await widget.lockService.authenticateWithBiometrics(
        reason: 'Verify identity to reset your PIN',
      );
    } on LockException catch (e) {
      if (!mounted) return;
      _showPinError(e.message);
      return;
    } finally {
      widget.onBiometricAuthStateChanged?.call(false);
    }

    if (!authenticated || !navContext.mounted || _unlocked) return;

    final updated = await PinEntrySheet.show(
      context: navContext,
      mode: PinEntryMode.setup,
      onCompleted: widget.lockService.setPin,
    );
    if (updated == true && mounted && !_unlocked) {
      _unlocked = true;
      widget.onUnlocked();
    }
  }

  Future<void> _confirmResetAllDataFromLock(BuildContext navContext) async {
    final resetCallback = widget.onResetAllData;
    if (resetCallback == null) return;

    final confirmed = await MConfirmDialog.show(
      context: navContext,
      title: 'Reset all data & remove PIN?',
      message:
          'This will permanently erase all transactions, categories, budgets, subscriptions, debts, photos, and remove your PIN. This cannot be undone.',
      confirmLabel: 'Reset All',
      isDestructive: true,
      icon: Icons.delete_forever_outlined,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isVerifying = true);
    await resetCallback();
    if (!mounted) return;
    _unlocked = true;
    widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final settingsState = context.watch<SettingsBloc>().state;
    final useBiometric = settingsState is SettingsLoaded
        ? settingsState.settings.useBiometric
        : false;
    final showBiometricButton = useBiometric && _biometricAvailable;

    return HeroControllerScope.none(
      child: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (navContext) => Material(
          color: isDark ? MColors.dark : MColors.light,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(MSizes.defaultSpace),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Container(
                    padding: const EdgeInsets.all(MSizes.lg),
                    decoration: BoxDecoration(
                      color: MColors.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      showBiometricButton
                          ? Icons.fingerprint
                          : Icons.lock_outline_rounded,
                      size: 48,
                      color: MColors.primary,
                    ),
                  ),
                  const SizedBox(height: MSizes.lg),
                  Text(
                    AppBranding.displayName,
                    style: Theme.of(navContext).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: MSizes.xs),
                  Text(
                    showBiometricButton
                        ? 'Use fingerprint or enter PIN'
                        : 'Enter your PIN to continue',
                    textAlign: TextAlign.center,
                    style: Theme.of(navContext).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(navContext)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                  if (showBiometricButton) ...[
                    const SizedBox(height: MSizes.md),
                    OutlinedButton.icon(
                      onPressed: () => _tryBiometricUnlock(auto: false),
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Unlock with fingerprint'),
                    ),
                  ],
                  const SizedBox(height: MSizes.lg),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: PinDots(
                      key: ValueKey('${_entry.length}_$_hasError'),
                      length: LockService.pinLength,
                      filledCount: _entry.length,
                      hasError: _hasError,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: MSizes.sm),
                    Text(
                      _errorMessage!,
                      style: Theme.of(navContext).textTheme.bodySmall?.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ] else if (_isVerifying) ...[
                    const SizedBox(height: MSizes.sm),
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                  const Spacer(),
                  PinKeypad(
                    showBiometric: false,
                    onDigit: _onDigit,
                    onBackspace: _onBackspace,
                  ),
                  const SizedBox(height: MSizes.sm),
                  TextButton(
                    onPressed: _isVerifying
                        ? null
                        : () => _onForgotPin(
                              navContext,
                              canUseBiometrics: showBiometricButton,
                            ),
                    child: const Text('Forgot PIN?'),
                  ),
                  const SizedBox(height: MSizes.sm),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
