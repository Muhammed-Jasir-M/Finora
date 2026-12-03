import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/constants/currencies.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/models/settings/app_settings.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/budget_repository.dart';
import 'package:finora/data/repositories/category_repository.dart';
import 'package:finora/data/repositories/debt_repository.dart';
import 'package:finora/data/repositories/recurring_repository.dart';
import 'package:finora/data/repositories/settings_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupException implements Exception {
  BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupService {
  BackupService({
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required BudgetRepository budgetRepository,
    required SettingsRepository settingsRepository,
    required DebtRepository debtRepository,
    required RecurringRepository recurringRepository,
    ReceiptStorage? receiptStorage,
  })  : _transactionRepository = transactionRepository,
        _categoryRepository = categoryRepository,
        _budgetRepository = budgetRepository,
        _settingsRepository = settingsRepository,
        _debtRepository = debtRepository,
        _recurringRepository = recurringRepository,
        _receiptStorage = receiptStorage ?? ReceiptStorage();

  /// v1 = single JSON with optional base64 photos.
  /// v2 = ZIP with `data.json` + `receipts/` image files.
  /// v3 = adds `recurring`, `debts`, and `autoLockTimeoutSeconds`.
  static const backupVersion = 3;

  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final BudgetRepository _budgetRepository;
  final SettingsRepository _settingsRepository;
  final DebtRepository _debtRepository;
  final RecurringRepository _recurringRepository;
  final ReceiptStorage _receiptStorage;

  Future<void> exportAndShare() async {
    final transactions = await _transactionRepository.getAll();
    final categories = await _categoryRepository.getAll();
    final budgets = await _budgetRepository.getAll();
    final debts = _debtRepository.getAll();
    final recurring = _recurringRepository.getAll();
    final settings = _settingsRepository.getSettingsSync();

    final archive = Archive();
    final receiptEntries = <MapEntry<String, List<int>>>[];

    final transactionMaps = <Map<String, dynamic>>[];
    for (final transaction in transactions) {
      final json = <String, dynamic>{
        'tId': transaction.tId,
        'category': _categoryToJson(transaction.category),
        'type': transaction.type.name,
        'amount': transaction.amount,
        'dateTime': transaction.dateTime.toUtc().toIso8601String(),
        'note': transaction.note,
      };

      final receiptFile = _receiptStorage.fileAt(transaction.receiptPath);
      if (receiptFile != null) {
        final extension = _extensionFromPath(receiptFile.path);
        final archivePath = 'receipts/${transaction.tId}$extension';
        final bytes = await receiptFile.readAsBytes();
        receiptEntries.add(MapEntry(archivePath, bytes));
        json['receiptFile'] = archivePath;
      }

      transactionMaps.add(json);
    }

    final payload = {
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'settings': _settingsToJson(settings),
      'categories': categories.map(_categoryToJson).toList(),
      'budgets': budgets.map(_budgetToJson).toList(),
      'transactions': transactionMaps,
      'debts': debts.map(_debtToJson).toList(),
      'recurring': recurring.map(_recurringToJson).toList(),
    };

    final jsonBytes = utf8.encode(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));

    for (final entry in receiptEntries) {
      archive.addFile(
        ArchiveFile(entry.key, entry.value.length, entry.value),
      );
    }

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes.isEmpty) {
      throw BackupException('Could not create backup archive');
    }

    final tempDir = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File(
      p.join(tempDir.path, 'finora_backup_$timestamp.zip'),
    );
    await file.writeAsBytes(zipBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/zip')],
        subject: '${AppBranding.displayName} backup',
        text: '${AppBranding.displayName} ZIP backup',
      ),
    );
  }

  Future<void> exportJsonAndShare() async {
    final transactions = await _transactionRepository.getAll();
    final categories = await _categoryRepository.getAll();
    final budgets = await _budgetRepository.getAll();
    final debts = _debtRepository.getAll();
    final recurring = _recurringRepository.getAll();
    final settings = _settingsRepository.getSettingsSync();

    final transactionMaps = transactions.map((t) {
      return <String, dynamic>{
        'tId': t.tId,
        'category': _categoryToJson(t.category),
        'type': t.type.name,
        'amount': t.amount,
        'dateTime': t.dateTime.toUtc().toIso8601String(),
        'note': t.note,
      };
    }).toList();

    final payload = {
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'settings': _settingsToJson(settings),
      'categories': categories.map(_categoryToJson).toList(),
      'budgets': budgets.map(_budgetToJson).toList(),
      'transactions': transactionMaps,
      'debts': debts.map(_debtToJson).toList(),
      'recurring': recurring.map(_recurringToJson).toList(),
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File(
      p.join(tempDir.path, 'finora_backup_$timestamp.json'),
    );
    await file.writeAsString(jsonString, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: '${AppBranding.displayName} data backup (JSON)',
        text: '${AppBranding.displayName} JSON backup (data only, no receipt photos)',
      ),
    );
  }

  Future<void> restoreFromFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Backup file not found');
    }

    final lower = filePath.toLowerCase();
    if (lower.endsWith('.zip')) {
      await _restoreFromZip(await file.readAsBytes());
      return;
    }

    if (lower.endsWith('.json')) {
      await _restoreFromLegacyJson(await file.readAsString());
      return;
    }

    // Try ZIP first (some pickers omit extension), then JSON.
    final bytes = await file.readAsBytes();
    try {
      await _restoreFromZip(bytes);
    } on BackupException {
      try {
        await _restoreFromLegacyJson(utf8.decode(bytes));
      } catch (_) {
        throw BackupException(
          'Unsupported backup file. Use a .zip or .json backup.',
        );
      }
    }
  }

  Future<void> _restoreFromZip(List<int> bytes) async {
    Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw BackupException('Invalid ZIP backup file');
    }

    final dataFile = archive.findFile('data.json');
    if (dataFile == null) {
      throw BackupException('Backup ZIP is missing data.json');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(dataFile.content));
    } catch (_) {
      throw BackupException('Backup data.json is corrupted');
    }
    if (decoded is! Map<String, dynamic>) {
      throw BackupException('Invalid backup file format');
    }

    _validateBackupPayload(decoded);

    final receiptBytesByPath = <String, List<int>>{};
    for (final file in archive.files) {
      if (!file.isFile) continue;
      final name = file.name.replaceAll('\\', '/');
      if (!name.startsWith('receipts/')) continue;
      final fileBytes = file.content;
      if (fileBytes.isNotEmpty) {
        receiptBytesByPath[name] = fileBytes;
      }
    }

    await _applyRestore(
      decoded,
      receiptBytesByArchivePath: receiptBytesByPath,
    );
  }

  Future<void> _restoreFromLegacyJson(String raw) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      throw BackupException('Invalid JSON backup file');
    }
    if (decoded is! Map<String, dynamic>) {
      throw BackupException('Invalid backup file format');
    }

    _validateBackupPayload(decoded);
    await _applyRestore(decoded);
  }

  void _validateBackupPayload(Map<String, dynamic> decoded) {
    final version = decoded['version'];
    if (version is! int || version < 1 || version > backupVersion) {
      throw BackupException('Unsupported backup version');
    }

    final settingsJson = decoded['settings'];
    final categoriesJson = decoded['categories'];
    final budgetsJson = decoded['budgets'];
    final transactionsJson = decoded['transactions'];

    if (settingsJson is! Map<String, dynamic> ||
        categoriesJson is! List ||
        budgetsJson is! List ||
        transactionsJson is! List) {
      throw BackupException('Backup file is missing required data');
    }

    if (version >= 3) {
      if (decoded['debts'] is! List || decoded['recurring'] is! List) {
        throw BackupException('Backup v3 file is missing debts or recurring data');
      }
    }
  }

  Future<void> _applyRestore(
    Map<String, dynamic> decoded, {
    Map<String, List<int>> receiptBytesByArchivePath = const {},
  }) async {
    // 1. Parse and validate everything in memory BEFORE clearing any existing data.
    final _ParsedBackup parsed;
    try {
      parsed = _parseBackup(
        decoded,
        receiptBytesByArchivePath: receiptBytesByArchivePath,
      );
    } catch (e) {
      if (e is BackupException) rethrow;
      throw BackupException('Backup file contains invalid or corrupted records');
    }

    // 2. Snapshot current state for rollback.
    final prevCategories = await _categoryRepository.getAll();
    final prevBudgets = await _budgetRepository.getAll();
    final prevTransactions = await _transactionRepository.getAll();
    final prevDebts = _debtRepository.getAll();
    final prevRecurring = _recurringRepository.getAll();
    final prevSettings = _settingsRepository.getSettingsSync();
    final prevReceipts = <String, ({List<int> bytes, String ext})>{};
    for (final tx in prevTransactions) {
      final file = _receiptStorage.fileAt(tx.receiptPath);
      if (file != null) {
        prevReceipts[tx.tId] = (
          bytes: await file.readAsBytes(),
          ext: _extensionFromPath(file.path),
        );
      }
    }

    // 3. Apply restore with rollback on failure.
    try {
      await _receiptStorage.clearAll();
      await _transactionRepository.clearAll();
      await _categoryRepository.clearAll();
      await _budgetRepository.clearAll();
      if (parsed.debts != null) {
        await _debtRepository.clearAll();
      }
      if (parsed.recurring != null) {
        await _recurringRepository.clearAll();
      }

      for (final category in parsed.categories) {
        await _categoryRepository.add(category);
      }
      for (final budget in parsed.budgets) {
        await _budgetRepository.add(budget);
      }
      for (final entry in parsed.transactions) {
        var tx = entry.transaction;
        if (entry.receiptBytes != null && entry.receiptBytes!.isNotEmpty) {
          final savedPath = await _receiptStorage.saveFromBytes(
            tx.tId,
            entry.receiptBytes!,
            extension: entry.receiptExtension ?? '.jpg',
          );
          if (savedPath != null) {
            tx = TransactionModel(
              tId: tx.tId,
              category: tx.category,
              type: tx.type,
              amount: tx.amount,
              dateTime: tx.dateTime,
              note: tx.note,
              receiptPath: savedPath,
            );
          }
        }
        await _transactionRepository.add(tx);
      }
      if (parsed.debts != null) {
        for (final debt in parsed.debts!) {
          await _debtRepository.add(debt);
        }
      }
      if (parsed.recurring != null) {
        for (final item in parsed.recurring!) {
          await _recurringRepository.addRecurring(item);
        }
      }
      await _settingsRepository.restoreSettings(parsed.settings);
    } catch (_) {
      // Roll back to previous snapshot so partial restore never leaves broken state.
      await _receiptStorage.clearAll();
      await _transactionRepository.clearAll();
      await _categoryRepository.clearAll();
      await _budgetRepository.clearAll();
      await _debtRepository.clearAll();
      await _recurringRepository.clearAll();

      for (final c in prevCategories) {
        await _categoryRepository.add(c);
      }
      for (final b in prevBudgets) {
        await _budgetRepository.add(b);
      }
      for (final tx in prevTransactions) {
        final receipt = prevReceipts[tx.tId];
        var restoredTx = tx;
        if (receipt != null) {
          final path = await _receiptStorage.saveFromBytes(
            tx.tId,
            receipt.bytes,
            extension: receipt.ext,
          );
          if (path != null) {
            restoredTx = TransactionModel(
              tId: tx.tId,
              category: tx.category,
              type: tx.type,
              amount: tx.amount,
              dateTime: tx.dateTime,
              note: tx.note,
              receiptPath: path,
            );
          }
        }
        await _transactionRepository.add(restoredTx);
      }
      for (final d in prevDebts) {
        await _debtRepository.add(d);
      }
      for (final r in prevRecurring) {
        await _recurringRepository.addRecurring(r);
      }
      await _settingsRepository.restoreSettings(prevSettings);

      throw BackupException(
        'Restore failed; your previous data was preserved.',
      );
    }
  }

  _ParsedBackup _parseBackup(
    Map<String, dynamic> decoded, {
    Map<String, List<int>> receiptBytesByArchivePath = const {},
  }) {
    final settingsJson = decoded['settings'] as Map<String, dynamic>;
    final categoriesJson = decoded['categories'] as List;
    final budgetsJson = decoded['budgets'] as List;
    final transactionsJson = decoded['transactions'] as List;

    final settings = _settingsFromJson(settingsJson);
    final categories = categoriesJson
        .map((e) => _categoryFromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final budgets = budgetsJson
        .map((e) => _budgetFromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final transactions = transactionsJson
        .map(
          (e) => _parseTransactionEntry(
            Map<String, dynamic>.from(e as Map),
            receiptBytesByArchivePath: receiptBytesByArchivePath,
          ),
        )
        .toList();

    final debtsJson = decoded['debts'];
    final debts = debtsJson is List
        ? debtsJson
            .map((e) => _debtFromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : null;

    final recurringJson = decoded['recurring'];
    final recurring = recurringJson is List
        ? recurringJson
            .map((e) => _recurringFromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : null;

    return _ParsedBackup(
      settings: settings,
      categories: categories,
      budgets: budgets,
      transactions: transactions,
      debts: debts,
      recurring: recurring,
    );
  }

  Map<String, dynamic> _settingsToJson(AppSettings settings) => {
        'themeMode': AppSettings.themeModeToString(settings.themeMode),
        'userName': settings.userName,
        'currencySymbol': settings.currencySymbol,
        'lockEnabled': settings.lockEnabled,
        'useBiometric': settings.useBiometric,
        'onboardingCompleted': settings.onboardingCompleted,
        'autoLockTimeoutSeconds': settings.autoLockTimeoutSeconds,
      };

  AppSettings _settingsFromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: AppSettings.themeModeFromString(
          json['themeMode'] as String? ?? 'system',
        ),
        userName: json['userName'] as String? ?? '',
        currencySymbol:
            json['currencySymbol'] as String? ?? CurrencyOptions.defaultSymbol,
        lockEnabled: json['lockEnabled'] as bool? ?? false,
        useBiometric: json['useBiometric'] as bool? ?? false,
        onboardingCompleted: json['onboardingCompleted'] as bool? ?? true,
        autoLockTimeoutSeconds:
            (json['autoLockTimeoutSeconds'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> _categoryToJson(CategoryModel category) => {
        'cId': category.cId,
        'title': category.title,
        'iconIndex': category.iconIndex,
        'color': category.color,
        'type': category.type.name,
      };

  CategoryModel _categoryFromJson(Map<String, dynamic> json) => CategoryModel(
        cId: json['cId'] as String,
        title: json['title'] as String,
        iconIndex: json['iconIndex'] as int,
        color: json['color'] as int,
        type: TransactionType.values.byName(json['type'] as String),
      );

  Map<String, dynamic> _budgetToJson(BudgetModel budget) => {
        'bId': budget.bId,
        'categoryId': budget.categoryId,
        'amountLimit': budget.amountLimit,
      };

  BudgetModel _budgetFromJson(Map<String, dynamic> json) => BudgetModel(
        bId: json['bId'] as String,
        categoryId: json['categoryId'] as String?,
        amountLimit: (json['amountLimit'] as num).toDouble(),
      );

  _ParsedTransaction _parseTransactionEntry(
    Map<String, dynamic> json, {
    Map<String, List<int>> receiptBytesByArchivePath = const {},
  }) {
    final transactionId = json['tId'] as String;
    List<int>? receiptBytes;
    String? receiptExtension;

    final receiptFile = json['receiptFile'] as String?;
    if (receiptFile != null && receiptFile.isNotEmpty) {
      final normalized = receiptFile.replaceAll('\\', '/');
      final bytes = receiptBytesByArchivePath[normalized];
      if (bytes != null && bytes.isNotEmpty) {
        receiptBytes = bytes;
        receiptExtension = _extensionFromPath(normalized);
      }
    } else {
      // Legacy v1 JSON backups embedded photos as base64.
      final receiptBase64 = json['receiptBase64'] as String?;
      if (receiptBase64 != null && receiptBase64.isNotEmpty) {
        receiptBytes = base64Decode(receiptBase64);
        receiptExtension = json['receiptExtension'] as String? ?? '.jpg';
      }
    }

    final transaction = TransactionModel(
      tId: transactionId,
      category: _categoryFromJson(
        Map<String, dynamic>.from(json['category'] as Map),
      ),
      type: TransactionType.values.byName(json['type'] as String),
      amount: (json['amount'] as num).toDouble(),
      dateTime: DateTime.parse(json['dateTime'] as String).toLocal(),
      note: json['note'] as String? ?? '',
    );

    return _ParsedTransaction(
      transaction: transaction,
      receiptBytes: receiptBytes,
      receiptExtension: receiptExtension,
    );
  }

  String _extensionFromPath(String path) {
    final ext = p.extension(path);
    if (ext.isEmpty) return '.jpg';
    return ext;
  }

  Map<String, dynamic> _debtToJson(DebtModel d) => {
        'id': d.id,
        'personName': d.personName,
        'type': d.type.name,
        'totalAmount': d.totalAmount,
        'date': d.date.toUtc().toIso8601String(),
        'dueDate': d.dueDate?.toUtc().toIso8601String(),
        'note': d.note,
        'isSettled': d.isSettled,
        'transactionId': d.transactionId,
        'settlements': d.settlements.map(_settlementToJson).toList(),
      };

  DebtModel _debtFromJson(Map<String, dynamic> json) => DebtModel(
        id: json['id'] as String,
        personName: json['personName'] as String,
        type: DebtType.values.byName(json['type'] as String),
        totalAmount: (json['totalAmount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String).toLocal(),
        dueDate: json['dueDate'] != null
            ? DateTime.parse(json['dueDate'] as String).toLocal()
            : null,
        note: json['note'] as String? ?? '',
        isSettled: json['isSettled'] as bool? ?? false,
        transactionId: json['transactionId'] as String?,
        settlements: (json['settlements'] as List? ?? [])
            .map((s) => _settlementFromJson(Map<String, dynamic>.from(s as Map)))
            .toList(),
      );

  Map<String, dynamic> _settlementToJson(DebtSettlementModel s) => {
        'id': s.id,
        'amount': s.amount,
        'date': s.date.toUtc().toIso8601String(),
        'note': s.note,
        'transactionId': s.transactionId,
      };

  DebtSettlementModel _settlementFromJson(Map<String, dynamic> json) =>
      DebtSettlementModel(
        id: json['id'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String).toLocal(),
        note: json['note'] as String? ?? '',
        transactionId: json['transactionId'] as String?,
      );

  Map<String, dynamic> _recurringToJson(RecurringTransactionModel r) => {
        'rId': r.rId,
        'title': r.title,
        'amount': r.amount,
        'type': r.type.name,
        'category': _categoryToJson(r.category),
        'frequency': r.frequency.name,
        'startDate': r.startDate.toUtc().toIso8601String(),
        'nextDueDate': r.nextDueDate.toUtc().toIso8601String(),
        'lastLoggedDate': r.lastLoggedDate?.toUtc().toIso8601String(),
        'autoLog': r.autoLog,
        'isActive': r.isActive,
        'note': r.note,
      };

  RecurringTransactionModel _recurringFromJson(Map<String, dynamic> json) =>
      RecurringTransactionModel(
        rId: json['rId'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        type: TransactionType.values.byName(json['type'] as String),
        category: _categoryFromJson(
          Map<String, dynamic>.from(json['category'] as Map),
        ),
        frequency:
            RecurrenceFrequency.values.byName(json['frequency'] as String),
        startDate: DateTime.parse(json['startDate'] as String).toLocal(),
        nextDueDate: DateTime.parse(json['nextDueDate'] as String).toLocal(),
        lastLoggedDate: json['lastLoggedDate'] != null
            ? DateTime.parse(json['lastLoggedDate'] as String).toLocal()
            : null,
        autoLog: json['autoLog'] as bool? ?? false,
        isActive: json['isActive'] as bool? ?? true,
        note: json['note'] as String? ?? '',
      );
}

class _ParsedBackup {
  _ParsedBackup({
    required this.settings,
    required this.categories,
    required this.budgets,
    required this.transactions,
    required this.debts,
    required this.recurring,
  });

  final AppSettings settings;
  final List<CategoryModel> categories;
  final List<BudgetModel> budgets;
  final List<_ParsedTransaction> transactions;
  final List<DebtModel>? debts;
  final List<RecurringTransactionModel>? recurring;
}

class _ParsedTransaction {
  _ParsedTransaction({
    required this.transaction,
    required this.receiptBytes,
    required this.receiptExtension,
  });

  final TransactionModel transaction;
  final List<int>? receiptBytes;
  final String? receiptExtension;
}
